using System.Reflection;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

// Windows screensaver host: a .scr is an exe that understands /s (run), /c (configure), /p <hwnd> (preview).
// It shows the shared web face (web/index.html) full screen on every monitor, via WebView2.
static class Program
{
    static readonly string AppData = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "WordClockSaver");
    static readonly string OptionsFile = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "WordClockSaver", "options.txt");

    [STAThread]
    static void Main(string[] args)
    {
        string mode = args.Length > 0 ? args[0].ToLowerInvariant().TrimStart('/', '-') : "c";
        mode = mode.Split(':')[0];

        if (mode == "p") return;            // preview pane in the settings dialog: not drawn.
        if (mode == "c") { Configure(); return; }

        Unpack();
        ApplicationConfiguration.Initialize();
        var forms = Screen.AllScreens.Select(s => new SaverForm(s.Bounds, Query())).ToList();
        foreach (var f in forms) f.Show();
        Application.Run();
    }

    static void Configure()
    {
        Directory.CreateDirectory(Path.GetDirectoryName(OptionsFile)!);
        if (!File.Exists(OptionsFile)) File.WriteAllText(OptionsFile, "lang=auto&theme=ember&footer=1&dots=1");
        MessageBox.Show("Edit the options file that opens next, then save.\n\nlang=auto|en|it   theme=ember|ice|green|mono\nfooter=0|1   dots=0|1   accent=%23rrggbb",
            "Word clock", MessageBoxButtons.OK, MessageBoxIcon.Information);
        System.Diagnostics.Process.Start(new System.Diagnostics.ProcessStartInfo("notepad.exe", OptionsFile) { UseShellExecute = true });
    }

    static string Query()
    {
        var q = File.Exists(OptionsFile) ? File.ReadAllText(OptionsFile).Trim() : "";
        return "saver=1" + (q.Length > 0 ? "&" + q : "");
    }

    static void Unpack()
    {
        var asm = Assembly.GetExecutingAssembly();
        foreach (var name in asm.GetManifestResourceNames().Where(n => n.StartsWith("web/") || n.StartsWith("core/")))
        {
            var dest = Path.Combine(AppData, name);
            Directory.CreateDirectory(Path.GetDirectoryName(dest)!);
            using var s = asm.GetManifestResourceStream(name)!;
            using var f = File.Create(dest);
            s.CopyTo(f);
        }
    }

    public static string WebRoot => AppData;
}

sealed class SaverForm : Form
{
    readonly WebView2 view = new();
    Point? start;
    readonly DateTime opened = DateTime.UtcNow;

    public SaverForm(Rectangle bounds, string query)
    {
        FormBorderStyle = FormBorderStyle.None;
        StartPosition = FormStartPosition.Manual;
        Bounds = bounds;
        TopMost = true;
        ShowInTaskbar = false;
        BackColor = Color.Black;
        Cursor.Hide();

        view.Dock = DockStyle.Fill;
        view.DefaultBackgroundColor = Color.Black;
        Controls.Add(view);

        Load += async (_, _) =>
        {
            var env = await CoreWebView2Environment.CreateAsync(null, Path.Combine(Program.WebRoot, "profile"));
            await view.EnsureCoreWebView2Async(env);
            var c = view.CoreWebView2;
            c.Settings.AreDefaultContextMenusEnabled = false;
            c.Settings.AreDevToolsEnabled = false;
            c.SetVirtualHostNameToFolderMapping("wordclock.local", Program.WebRoot, CoreWebView2HostResourceAccessKind.Allow);
            c.Navigate("https://wordclock.local/web/index.html?" + query);
        };

        // WebView2 swallows input, so ask the page's host window: key, click or real mouse movement ends the saver.
        KeyPreview = true;
        KeyDown += (_, _) => Quit();
        MouseDown += (_, _) => Quit();
        MouseMove += (_, e) => Moved(e.Location);
        view.CoreWebView2InitializationCompleted += (_, _) =>
        {
            view.CoreWebView2.Settings.IsStatusBarEnabled = false;
            view.CoreWebView2.ContextMenuRequested += (_, e) => e.Handled = true;
        };
        view.KeyDown += (_, _) => Quit();
        view.MouseDown += (_, _) => Quit();
        view.MouseMove += (_, e) => Moved(e.Location);
    }

    void Moved(Point p)
    {
        if ((DateTime.UtcNow - opened).TotalMilliseconds < 800) return;   // ignore the jitter of starting up
        if (start is null) { start = p; return; }
        if (Math.Abs(p.X - start.Value.X) + Math.Abs(p.Y - start.Value.Y) > 10) Quit();
    }

    static void Quit() { Cursor.Show(); Environment.Exit(0); }
}
