using WpfKit.Settings;
using WpfKit.Windows;

namespace LabelDiffTool.App.Services;

/// <summary>
/// User preferences kept between sessions in %APPDATA%\LabelDiffTool\settings.json, through WpfKit: a corrupt or
/// unreadable file gives the defaults, a failed save is ignored. A new preference is a new property.
/// </summary>
public sealed class AppSettings
{
    /// <summary>The main window's size and position; null until the tool was closed once.</summary>
    public WindowPlacement? Window { get; set; }

    public static JsonSettingsStore<AppSettings> Open() => JsonSettingsStore<AppSettings>.ForApp("LabelDiffTool");
}
