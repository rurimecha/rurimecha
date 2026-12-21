using System;
using System.IO;
using WixToolset.Dtf.WindowsInstaller;
using FileAttributes = System.IO.FileAttributes;

public static class InstallerActions
{
    public static string InstallationDirectory(string selected, string previous)
    {
        string path = Path.GetFullPath(selected);
        string trimmed = path.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar);
        if (string.Equals(trimmed, previous.TrimEnd(Path.DirectorySeparatorChar, Path.AltDirectorySeparatorChar), StringComparison.OrdinalIgnoreCase) ||
            string.Equals(Path.GetFileName(trimmed), "Rurimecha", StringComparison.OrdinalIgnoreCase))
            return path;
        return Path.Combine(path, "Rurimecha");
    }

    [CustomAction]
    public static ActionResult NormalizeInstallFolder(Session session)
    {
        try
        {
            string selected = session["INSTALLFOLDER"];
            string target = InstallationDirectory(selected, session["RURI_PREVIOUS_INSTALLFOLDER"]);
            if (!string.Equals(selected.TrimEnd('\\'), target.TrimEnd('\\'), StringComparison.OrdinalIgnoreCase))
                session.SetTargetPath("INSTALLFOLDER", target);
            return ActionResult.Success;
        }
        catch (Exception error) { return Fail(session, "无法使用所选安装位置。请选择可写的文件夹后重试。", error); }
    }

    private static string DataDirectory()
    {
        return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Rurimecha", "data");
    }

    // Only the fixed application data root is removable. Never take its path
    // from MSI properties, a media source, or the selected install directory.
    private static void CheckDirectoryLinks(string directory)
    {
        // Only inspect directory boundaries. Model file names and package layouts
        // do not determine whether a store can be removed.
        foreach (string child in Directory.EnumerateDirectories(directory))
        {
            if ((File.GetAttributes(child) & FileAttributes.ReparsePoint) != 0)
                throw new IOException("Linked directory inside application data.");
            CheckDirectoryLinks(child);
        }
    }

    private static string ExtendedPath(string directory)
    {
        string path = Path.GetFullPath(directory);
        return path.StartsWith(@"\\", StringComparison.Ordinal)
            ? @"\\?\UNC\" + path.Substring(2)
            : @"\\?\" + path;
    }

    private static bool CheckDataDirectory(string directory)
    {
        var root = new DirectoryInfo(directory);
        for (DirectoryInfo current = root; current != null; current = current.Parent)
        {
            FileAttributes attrs;
            try { attrs = File.GetAttributes(current.FullName); }
            catch (FileNotFoundException) { return false; }
            catch (DirectoryNotFoundException) { return false; }
            if ((attrs & FileAttributes.ReparsePoint) != 0 || (attrs & FileAttributes.Directory) == 0)
                throw new IOException("Unsafe application data directory.");
        }

        // Never create a lock or modify the profile during MSI preflight.
        string lockPath = Path.Combine(root.FullName, "core.lock");
        try
        {
            if ((File.GetAttributes(lockPath) & FileAttributes.ReparsePoint) != 0)
                throw new IOException("Unsafe application lock.");
            using (File.Open(lockPath, FileMode.Open, FileAccess.ReadWrite, FileShare.None)) { }
        }
        catch (FileNotFoundException) { }
        CheckDirectoryLinks(ExtendedPath(root.FullName));
        return true;
    }

    public sealed class DataRemoval : MarshalByRefObject
    {
        public bool Run(bool clear)
        {
            string directory = DataDirectory();
            if (!CheckDataDirectory(directory)) return false;
            if (clear) Directory.Delete(ExtendedPath(directory), true);
            return true;
        }
    }

    private static bool RunRemoval(bool clear)
    {
        // msiexec can cache legacy path handling before the custom action loads.
        // Use the same isolated CLR settings for preflight and deletion so both
        // accept extended paths, including deeply nested models from older builds.
        Type action = typeof(DataRemoval);
        string dir = Path.GetDirectoryName(action.Assembly.Location);
        var domain = AppDomain.CreateDomain("Ruri data removal", null, new AppDomainSetup {
            ApplicationBase = dir,
            TargetFrameworkName = ".NETFramework,Version=v4.8",
            ConfigurationFile = Path.Combine(dir, "CustomAction.config")
        });
        try
        {
            var worker = (DataRemoval)domain.CreateInstanceFromAndUnwrap(action.Assembly.Location, action.FullName);
            return worker.Run(clear);
        }
        finally { AppDomain.Unload(domain); }
    }

    [CustomAction]
    public static ActionResult PrepareRemoveData(Session session)
    {
        try
        {
            if (RunRemoval(false)) session["RuriClearChecked"] = "1";
            return ActionResult.Success;
        }
        catch (Exception error) { return Fail(session, "未开始卸载。请从系统托盘退出 Ruri，确认数据目录可读写，且该目录及其中的子目录都不是链接。请重试，或取消勾选数据清理。", error); }
    }

    [CustomAction]
    public static ActionResult RemoveUserData(Session session)
    {
        try { RunRemoval(true); return ActionResult.Success; }
        catch (Exception error) { return Fail(session, @"程序已卸载，但未能清除全部数据。请按 Win+R 打开 %LOCALAPPDATA%\Rurimecha\data，核对剩余文件并保留需要的资料。", error); }
    }

    private static ActionResult Fail(Session session, string message, Exception error)
    {
        if (error != null) session.Log(error.ToString());
        using (var record = new Record(0))
        {
            record.FormatString = message;
            session.Message(InstallMessage.Error, record);
        }
        return ActionResult.Failure;
    }
}
