use gtk::gdk;
use gtk::gio;
use gtk::glib;
use gtk::prelude::*;
use gtk::{
    Application, ApplicationWindow, Box as GtkBox, Button, CssProvider, Grid, Label, Orientation,
    PolicyType, ProgressBar, ScrolledWindow,
};
use std::cell::RefCell;
use std::ffi::CString;
use std::fs;
use std::process::{Command, Stdio};
use std::rc::Rc;
use std::time::Duration;

const APP_ID: &str = "org.sbeamos.Center";

#[derive(Clone, Copy)]
struct CpuSnapshot {
    total: u64,
    idle: u64,
}

fn cpu_snapshot() -> Option<CpuSnapshot> {
    let data = fs::read_to_string("/proc/stat").ok()?;
    let line = data.lines().next()?;
    let values: Vec<u64> = line
        .strip_prefix("cpu ")?
        .split_whitespace()
        .filter_map(|v| v.parse().ok())
        .collect();
    if values.len() < 4 {
        return None;
    }
    // guest and guest_nice are already included in user/nice.
    Some(CpuSnapshot {
        total: values.iter().take(8).sum(),
        idle: values[3] + values.get(4).copied().unwrap_or(0),
    })
}

fn memory_snapshot() -> Option<(u64, u64)> {
    let data = fs::read_to_string("/proc/meminfo").ok()?;
    let mut total = 0;
    let mut available = 0;
    for line in data.lines() {
        let mut fields = line.split_whitespace();
        match fields.next()? {
            "MemTotal:" => total = fields.next()?.parse::<u64>().ok()?.saturating_mul(1024),
            "MemAvailable:" => available = fields.next()?.parse::<u64>().ok()?.saturating_mul(1024),
            _ => {}
        }
    }
    if total == 0 {
        None
    } else {
        Some((total, total.saturating_sub(available)))
    }
}

fn gpu_snapshot() -> Option<u32> {
    let drm = fs::read_dir("/sys/class/drm").ok()?;
    for entry in drm.flatten() {
        let name = entry.file_name();
        if !name.to_string_lossy().starts_with("card") {
            continue;
        }
        let candidates = [
            entry.path().join("device/gpu_busy_percent"),
            entry.path().join("device/gt_busy_percent"),
            entry.path().join("gt_busy_percent"),
        ];
        for path in candidates {
            if let Ok(value) = fs::read_to_string(path)
                && let Ok(percent) = value.trim().parse::<u32>()
                && percent <= 100
            {
                return Some(percent);
            }
        }
    }
    None
}

fn disk_snapshot() -> Option<(u64, u64, u64)> {
    let path = CString::new("/").ok()?;
    let mut stats = std::mem::MaybeUninit::<libc::statvfs>::uninit();
    let result = unsafe { libc::statvfs(path.as_ptr(), stats.as_mut_ptr()) };
    if result != 0 {
        return None;
    }
    let stats = unsafe { stats.assume_init() };
    let block = stats.f_frsize;
    let total = stats.f_blocks.saturating_mul(block);
    let free = stats.f_bavail.saturating_mul(block);
    Some((total, total.saturating_sub(free), free))
}

fn human_bytes(value: u64) -> String {
    let mut amount = value as f64;
    for unit in ["B", "KB", "MB", "GB", "TB"] {
        if amount < 1024.0 || unit == "TB" {
            return format!("{amount:.1} {unit}");
        }
        amount /= 1024.0;
    }
    format!("{amount:.1} TB")
}

#[derive(Clone)]
struct MetricCard {
    value: Label,
    progress: ProgressBar,
    detail: Label,
}
impl MetricCard {
    fn new(title: &str, subtitle: &str) -> (GtkBox, Self) {
        let card = GtkBox::new(Orientation::Vertical, 10);
        card.add_css_class("metric-card");
        let heading = Label::new(Some(title));
        heading.set_xalign(0.0);
        heading.add_css_class("card-heading");
        card.append(&heading);
        let value = Label::new(Some("—"));
        value.set_xalign(0.0);
        value.add_css_class("metric-value");
        card.append(&value);
        let progress = ProgressBar::new();
        progress.set_show_text(true);
        progress.add_css_class("metric-progress");
        card.append(&progress);
        let detail = Label::new(Some(subtitle));
        detail.set_xalign(0.0);
        detail.set_wrap(true);
        detail.add_css_class("dim-label");
        card.append(&detail);
        (
            card,
            Self {
                value,
                progress,
                detail,
            },
        )
    }

    fn update(&self, value: &str, fraction: Option<f64>, detail: &str) {
        self.value.set_text(value);
        if let Some(fraction) = fraction {
            let fraction = fraction.clamp(0.0, 1.0);
            self.progress.set_visible(true);
            self.progress.set_fraction(fraction);
            self.progress
                .set_text(Some(&format!("{:.0}%", fraction * 100.0)));
        } else {
            self.progress.set_visible(false);
        }
        self.detail.set_text(detail);
    }
}

fn apply_theme(provider: &CssProvider, dark: bool) {
    let css = if dark {
        r#"
      .app-background { background: #172329; color: #e6eff1; }
      .app-header, .metric-card, .action-card { background: #223139; color: #e6eff1; border: 1px solid rgba(220,240,243,.10); border-radius: 15px; }
      .metric-value { color: #e6eff1; }
      .card-heading, .dim-label, .footer-label { color: #a9bbc0; }
      .section-heading { color: #62c4ca; font-size: 11px; font-weight: 800; letter-spacing: 1.3px; }
      .brand-mark { color: #ffffff; background: #087f8c; border-radius: 14px; font-size: 27px; }
      .page-title { font-size: 23px; font-weight: 750; }
      .metric-progress trough { background: #354950; border-radius: 99px; min-height: 7px; }
      .metric-progress progress { background: #39aeb7; border-radius: 99px; min-height: 7px; }
      .action-card { padding: 15px; }
      .action-card:hover { background: #2b454c; border-color: #55aeb5; }
    "#
    } else {
        r#"
      .app-background { background: #f2f5f7; color: #17252d; }
      .app-header, .metric-card, .action-card { background: #ffffff; color: #20343c; border: 1px solid rgba(23,37,45,.09); border-radius: 15px; }
      .metric-value { color: #17252d; }
      .card-heading { color: #53656d; }
      .dim-label { color: #73838a; }
      .footer-label { color: #829097; }
      .section-heading { color: #087f8c; font-size: 11px; font-weight: 800; letter-spacing: 1.3px; }
      .brand-mark { color: #ffffff; background: #087f8c; border-radius: 14px; font-size: 27px; }
      .page-title { font-size: 23px; font-weight: 750; }
      .metric-progress trough { background: #e4ecee; border-radius: 99px; min-height: 7px; }
      .metric-progress progress { background: #087f8c; border-radius: 99px; min-height: 7px; }
      .action-card { padding: 15px; }
      .action-card:hover { background: #e5f3f3; border-color: #8ac8cb; }
    "#
    };
    provider.load_from_data(css);
}

fn launch(command: &str) -> Result<(), String> {
    Command::new(command)
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .map(|_| ())
        .map_err(|error| format!("无法启动 {command}: {error}"))
}

fn add_action(
    grid: &Grid,
    column: i32,
    row: i32,
    label: &str,
    icon: &str,
    command: &'static str,
    status: &Label,
) {
    let button = Button::new();
    button.add_css_class("action-card");
    button.set_hexpand(true);
    button.set_halign(gtk::Align::Fill);
    button.set_focusable(true);
    button.set_tooltip_text(Some(&format!("打开 {label}")));
    let inner = GtkBox::new(Orientation::Horizontal, 12);
    let image = gtk::Image::from_icon_name(icon);
    image.set_pixel_size(24);
    inner.append(&image);
    let text = Label::new(Some(label));
    text.set_xalign(0.0);
    text.set_hexpand(true);
    inner.append(&text);
    let arrow = Label::new(Some("›"));
    arrow.add_css_class("dim-label");
    inner.append(&arrow);
    button.set_child(Some(&inner));
    let status = status.clone();
    let label = label.to_string();
    button.connect_clicked(move |_| match launch(command) {
        Ok(()) => status.set_text(&format!("已启动：{label}")),
        Err(error) => status.set_text(&error),
    });
    grid.attach(&button, column, row, 1, 1);
}

fn build_ui(app: &Application) {
    let window = ApplicationWindow::builder()
        .application(app)
        .title("Sbeam Center")
        .default_width(900)
        .default_height(700)
        .build();
    window.set_size_request(620, 520);
    let root = GtkBox::new(Orientation::Vertical, 0);
    root.add_css_class("app-background");
    window.set_child(Some(&root));

    let header = GtkBox::new(Orientation::Horizontal, 12);
    header.add_css_class("app-header");
    header.set_margin_top(22);
    header.set_margin_bottom(20);
    header.set_margin_start(26);
    header.set_margin_end(26);
    let emblem = Label::new(Some("✦"));
    emblem.add_css_class("brand-mark");
    emblem.set_size_request(46, 46);
    header.append(&emblem);
    let titles = GtkBox::new(Orientation::Vertical, 2);
    let title = Label::new(Some("Sbeam Center"));
    title.set_xalign(0.0);
    title.add_css_class("page-title");
    let subtitle = Label::new(Some("Your system, at a glance."));
    subtitle.set_xalign(0.0);
    subtitle.add_css_class("dim-label");
    titles.append(&title);
    titles.append(&subtitle);
    header.append(&titles);
    root.append(&header);

    let scroller = ScrolledWindow::new();
    scroller.set_policy(PolicyType::Never, PolicyType::Automatic);
    scroller.set_hexpand(true);
    scroller.set_vexpand(true);
    root.append(&scroller);
    let content = GtkBox::new(Orientation::Vertical, 22);
    content.set_margin_start(26);
    content.set_margin_end(26);
    content.set_margin_bottom(28);
    scroller.set_child(Some(&content));

    let section = Label::new(Some("PERFORMANCE"));
    section.set_xalign(0.0);
    section.add_css_class("section-heading");
    content.append(&section);
    let grid = Grid::new();
    grid.set_column_spacing(14);
    grid.set_row_spacing(14);
    grid.set_column_homogeneous(true);
    content.append(&grid);
    let (card, cpu) = MetricCard::new("Processor", "Usage across all CPU cores");
    grid.attach(&card, 0, 0, 1, 1);
    let (card, memory) = MetricCard::new("Memory", "Used physical memory");
    grid.attach(&card, 1, 0, 1, 1);
    let (card, storage) = MetricCard::new("Storage", "Root filesystem usage");
    grid.attach(&card, 0, 1, 1, 1);
    let (card, gpu) = MetricCard::new(
        "Graphics",
        "Hardware utilization when exposed by the driver",
    );
    grid.attach(&card, 1, 1, 1, 1);

    let quick = Label::new(Some("QUICK ACCESS"));
    quick.set_xalign(0.0);
    quick.add_css_class("section-heading");
    content.append(&quick);
    let actions = Grid::new();
    actions.set_column_spacing(10);
    actions.set_row_spacing(10);
    actions.set_column_homogeneous(true);
    content.append(&actions);
    let action_status = Label::new(Some("选择一个快捷入口以打开系统工具"));
    action_status.set_xalign(0.0);
    action_status.add_css_class("dim-label");
    action_status.set_wrap(true);
    add_action(
        &actions,
        0,
        0,
        "System Settings",
        "preferences-system-symbolic",
        "gnome-control-center",
        &action_status,
    );
    add_action(
        &actions,
        1,
        0,
        "Task Manager",
        "utilities-system-monitor-symbolic",
        "gnome-system-monitor",
        &action_status,
    );
    add_action(
        &actions,
        0,
        1,
        "Disks & Drives",
        "drive-harddisk-symbolic",
        "gnome-disks",
        &action_status,
    );
    add_action(
        &actions,
        1,
        1,
        "Terminal",
        "utilities-terminal-symbolic",
        "ptyxis",
        &action_status,
    );
    content.append(&action_status);
    let footer = Label::new(Some(
        "SbeamOS · Live system metrics · Refreshes every 2 seconds",
    ));
    footer.set_xalign(0.0);
    footer.add_css_class("footer-label");
    content.append(&footer);

    let provider = CssProvider::new();
    if let Some(display) = gdk::Display::default() {
        gtk::style_context_add_provider_for_display(
            &display,
            &provider,
            gtk::STYLE_PROVIDER_PRIORITY_APPLICATION,
        );
    }
    let settings = gio::Settings::new("org.gnome.desktop.interface");
    let update_theme = {
        let provider = provider.clone();
        move |scheme: &str| apply_theme(&provider, scheme == "prefer-dark")
    };
    update_theme(&settings.string("color-scheme"));
    settings.connect_changed(Some("color-scheme"), move |settings, _| {
        update_theme(&settings.string("color-scheme"))
    });

    let previous_cpu = Rc::new(RefCell::new(cpu_snapshot()));
    let metrics = (cpu, memory, storage, gpu);
    glib::timeout_add_local(Duration::from_secs(2), move || {
        let current = cpu_snapshot();
        if let (Some(now), Some(before)) = (current, *previous_cpu.borrow()) {
            let total_delta = now.total.saturating_sub(before.total);
            let idle_delta = now.idle.saturating_sub(before.idle);
            let usage = if total_delta == 0 {
                0.0
            } else {
                ((total_delta.saturating_sub(idle_delta)) as f64 / total_delta as f64 * 100.0)
                    .clamp(0.0, 100.0)
            };
            metrics.0.update(
                &format!("{usage:.0}%"),
                Some(usage / 100.0),
                &format!(
                    "{} logical CPU cores",
                    std::thread::available_parallelism()
                        .map(|n| n.get())
                        .unwrap_or(1)
                ),
            );
        }
        *previous_cpu.borrow_mut() = current;
        if let Some((total, used)) = memory_snapshot() {
            let ratio = used as f64 / total as f64;
            metrics.1.update(
                &human_bytes(used),
                Some(ratio),
                &format!(
                    "{} total · {} available",
                    human_bytes(total),
                    human_bytes(total.saturating_sub(used))
                ),
            );
        }
        if let Some((total, used, free)) = disk_snapshot() {
            metrics.2.update(
                &human_bytes(used),
                Some(if total == 0 {
                    0.0
                } else {
                    used as f64 / total as f64
                }),
                &format!("{} total · {} free", human_bytes(total), human_bytes(free)),
            );
        } else {
            metrics.2.update(
                "Unavailable",
                None,
                "Root filesystem statistics are unavailable",
            );
        }
        if let Some(value) = gpu_snapshot() {
            metrics.3.update(
                &format!("{value}%"),
                Some(value as f64 / 100.0),
                "GPU engine utilization",
            );
        } else {
            metrics.3.update(
                "Not exposed",
                None,
                "GPU utilization is not exported by the current driver",
            );
        }
        glib::ControlFlow::Continue
    });
    window.present();
}

fn main() -> glib::ExitCode {
    let app = Application::builder().application_id(APP_ID).build();
    app.connect_activate(build_ui);
    app.run()
}
