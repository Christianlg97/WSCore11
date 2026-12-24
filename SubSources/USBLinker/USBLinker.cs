// WinSlim USBLinker 25.1 - native monitor.
// C# 5 for the compiler bundled with .NET Framework 4.x; build with Build-USBLinker.ps1.
// Behaviour mirrors the PowerShell monitor embedded in StorageLinker_Install.ps1, which the
// installer keeps as a fallback. Both share the manifest, mutex and ready file: keep them in sync.
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Globalization;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Principal;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;

[assembly: AssemblyTitle("WinSlim USBLinker")]
[assembly: AssemblyDescription("WinSlim USBLinker: per-user storage shortcuts")]
[assembly: AssemblyProduct("WinSlim USBLinker")]
[assembly: AssemblyCompany("WinSlim")]
[assembly: AssemblyVersion("25.1.0.0")]
[assembly: AssemblyFileVersion("25.1.0.0")]

namespace WinSlim.USBLinker
{
    public sealed class ShortcutRecord
    {
        public string Path;
        public string Root;
        public string Label;
        public string Token;
        public string Hash;
    }

    public sealed class DriveEntry
    {
        public string State; // Active, Excluded or Unknown.
        public string Label;
        public bool? MediaReady; // Only removable drives and fixed drives still initializing.

        public DriveEntry(string state, string label)
        {
            State = state;
            Label = label;
        }
    }

    public sealed class DriveSnapshot
    {
        public bool Available = true;
        public readonly Dictionary<string, DriveEntry> Drives = new Dictionary<string, DriveEntry>(StringComparer.OrdinalIgnoreCase);
    }

    // Lazy view of a drive, so excluded drives (network, optical) are never queried for readiness.
    public abstract class DriveSource
    {
        public abstract string Name { get; }
        public abstract string TypeName { get; }
        public abstract bool IsReady { get; }
        public abstract string ReadVolumeLabel(); // Throws on failure, unlike a swallowed property read.
    }

    internal sealed class SystemDrive : DriveSource
    {
        private readonly DriveInfo drive;
        public SystemDrive(DriveInfo drive) { this.drive = drive; }
        public override string Name { get { return drive.Name; } }
        public override string TypeName { get { return drive.DriveType.ToString(); } }
        public override bool IsReady { get { return drive.IsReady; } }
        public override string ReadVolumeLabel() { return drive.VolumeLabel; }
    }

    public class Monitor : IDisposable
    {
        public const string ProductVersion = "25.1";
        public const string ManifestVersion = "24.0"; // Unchanged format, shared with the PowerShell monitor.
        private const string OwnerMarker = "WinSlim.USBLinker:";
        private const long MaxShortcutBytes = 1048576; // Owned shortcuts are ~2 KB; a larger file cannot match its hash.

        private static readonly RegexOptions Insensitive = RegexOptions.IgnoreCase | RegexOptions.CultureInvariant;
        private static readonly Regex RootPattern = new Regex(@"^[A-Z]:\\$", Insensitive);
        private static readonly Regex HashPattern = new Regex(@"^[A-Fa-f0-9]{64}$", Insensitive);
        private static readonly Regex DraftPattern = new Regex(@"^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}\.lnk$", Insensitive);
        private static readonly Regex TemporaryPattern = new Regex(@"^(state|ready)\.json\.[0-9a-f]{32}\.tmp$", Insensitive);
        private static readonly Regex LegacyNamePattern = new Regex(@"^.+ \(([A-Z])\)\.lnk$", Insensitive);
        private static readonly Regex LegacyIconPattern = new Regex(@"^(?:.*\\)?imageres\.dll,-35$", Insensitive);
        private static readonly Regex IllegalLabelPattern = new Regex("[\\x00-\\x1f<>:\"/\\\\|?*]", Insensitive);
        private static readonly Regex WhitespacePattern = new Regex(@"\s+", Insensitive);

        public string Desktop;
        public string StateDirectory;
        public string StatePath;
        public string ReadyPath;
        public string ExplorerPath;
        public string IconLocation;
        public string SystemRoot;
        public List<ShortcutRecord> Records = new List<ShortcutRecord>();
        public readonly Dictionary<string, string> Published = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        public readonly Dictionary<string, string> Stamps = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        public readonly Dictionary<string, int> NotReadyCounts = new Dictionary<string, int>(StringComparer.OrdinalIgnoreCase);
        public bool NeedsRetry;
        public bool StateDirty;
        public bool DesktopChanged;
        private readonly Dictionary<string, DateTime> logTimes = new Dictionary<string, DateTime>(StringComparer.OrdinalIgnoreCase);
        private object shell;

        public Monitor(string desktop, string stateDirectory)
        {
            Desktop = desktop;
            StateDirectory = stateDirectory;
            StatePath = Path.Combine(stateDirectory, "state.json");
            ReadyPath = Path.Combine(stateDirectory, "ready.json");
            string windows = Environment.GetEnvironmentVariable("WINDIR");
            if (string.IsNullOrEmpty(windows)) windows = Environment.GetFolderPath(Environment.SpecialFolder.Windows);
            ExplorerPath = Path.Combine(windows, "explorer.exe");
            IconLocation = Path.Combine(windows, @"System32\imageres.dll") + ",-35";
            SystemRoot = Path.GetPathRoot(windows);
        }

        public void Dispose()
        {
            ReleaseCom(shell);
            shell = null;
        }

        // ---- Logging and persistence -------------------------------------------------------

        public void WriteLog(string message)
        {
            try
            {
                DateTime now = DateTime.UtcNow;
                DateTime last;
                if (logTimes.TryGetValue(message, out last) && (now - last).TotalSeconds < 60) return;
                if (logTimes.Count > 64) logTimes.Clear();
                logTimes[message] = now;
                string path = Path.Combine(StateDirectory, "monitor.log");
                if (File.Exists(path) && new FileInfo(path).Length >= 131072)
                {
                    string rotated = path + ".1";
                    if (File.Exists(rotated)) File.Delete(rotated);
                    File.Move(path, rotated);
                }
                File.AppendAllText(path, now.ToString("o", CultureInfo.InvariantCulture) + " " + message + Environment.NewLine);
            }
            catch { }
        }

        public static void WriteAtomicJson(string path, string json)
        {
            string temporary = path + "." + Guid.NewGuid().ToString("N") + ".tmp";
            try
            {
                File.WriteAllText(temporary, json, new UTF8Encoding(false));
                if (File.Exists(path)) File.Replace(temporary, path, null);
                else File.Move(temporary, path);
            }
            finally
            {
                if (File.Exists(temporary)) File.Delete(temporary);
            }
        }

        public bool IsValidRecord(ShortcutRecord record)
        {
            try
            {
                Guid token;
                if (record == null || record.Root == null || !RootPattern.IsMatch(record.Root) ||
                    !Guid.TryParse(record.Token, out token) || record.Hash == null || !HashPattern.IsMatch(record.Hash)) return false;
                string path = Path.GetFullPath(record.Path);
                string leaf = Path.GetFileName(path);
                if (leaf.IndexOfAny(Path.GetInvalidFileNameChars()) >= 0 || leaf != leaf.TrimEnd(' ', '.')) return false;
                return SamePath(path, record.Path) && SamePath(Path.GetDirectoryName(path), Desktop.TrimEnd('\\')) &&
                    SamePath(Path.GetExtension(path), ".lnk");
            }
            catch { return false; }
        }

        public List<ShortcutRecord> ReadState()
        {
            var records = new List<ShortcutRecord>();
            if (!File.Exists(StatePath)) return records;
            try
            {
                var state = Json.Parse(File.ReadAllText(StatePath)) as Dictionary<string, object>;
                object list;
                if (state == null || Json.GetString(state, "Version") != ManifestVersion ||
                    !state.TryGetValue("Records", out list) || list == null) throw new InvalidDataException("Formato de manifiesto incompatible.");
                var seen = NewSet();
                foreach (object item in Json.AsList(list))
                {
                    ShortcutRecord record = ToRecord(item as Dictionary<string, object>);
                    if (IsValidRecord(record) && !seen.ContainsKey(record.Path))
                    {
                        seen[record.Path] = true;
                        records.Add(record);
                    }
                    else WriteLog("Registro de acceso inválido omitido; el archivo se conserva.");
                }
            }
            catch (Exception e) { WriteLog("No se puede leer el manifiesto: " + e.Message); }
            return records;
        }

        private static ShortcutRecord ToRecord(Dictionary<string, object> item)
        {
            if (item == null) return null;
            var record = new ShortcutRecord();
            record.Path = Json.GetString(item, "Path");
            record.Root = Json.GetString(item, "Root");
            record.Label = Json.GetString(item, "Label");
            record.Token = Json.GetString(item, "Token");
            record.Hash = Json.GetString(item, "Hash");
            return record;
        }

        public virtual void SaveState()
        {
            var json = new StringBuilder();
            json.Append("{\r\n  \"Version\": ").Append(Json.Quote(ManifestVersion)).Append(",\r\n  \"Records\": [");
            for (int index = 0; index < Records.Count; index++)
            {
                ShortcutRecord record = Records[index];
                json.Append(index == 0 ? "\r\n    {" : ",\r\n    {");
                json.Append("\"Path\": ").Append(Json.Quote(record.Path));
                json.Append(", \"Root\": ").Append(Json.Quote(record.Root));
                json.Append(", \"Label\": ").Append(Json.Quote(record.Label));
                json.Append(", \"Token\": ").Append(Json.Quote(record.Token));
                json.Append(", \"Hash\": ").Append(Json.Quote(record.Hash)).Append('}');
            }
            json.Append(Records.Count == 0 ? "]\r\n}\r\n" : "\r\n  ]\r\n}\r\n");
            WriteAtomicJson(StatePath, json.ToString());
            StateDirty = false;
        }

        public void WriteReady(string sid, DateTime startedUtc)
        {
            uint sessionId;
            if (!NativeMethods.ProcessIdToSessionId(NativeMethods.GetCurrentProcessId(), out sessionId)) sessionId = 0;
            WriteAtomicJson(ReadyPath, "{\"PID\": " + NativeMethods.GetCurrentProcessId().ToString(CultureInfo.InvariantCulture) +
                ", \"SID\": " + Json.Quote(sid) + ", \"SessionId\": " + sessionId.ToString(CultureInfo.InvariantCulture) +
                ", \"Version\": " + Json.Quote(ProductVersion) + ", \"Engine\": \"native\", \"StartedUtc\": " +
                Json.Quote(startedUtc.ToString("o", CultureInfo.InvariantCulture)) + "}\r\n");
        }

        public void ClearStaleTemporaryFiles()
        {
            // Leftovers of an interrupted run: shortcut drafts and atomic-write temporaries.
            foreach (string file in Directory.GetFiles(StateDirectory))
            {
                string name = Path.GetFileName(file);
                if (DraftPattern.IsMatch(name) || TemporaryPattern.IsMatch(name))
                {
                    try { File.Delete(file); }
                    catch (Exception e) { WriteLog("No se puede borrar el temporal " + name + ": " + e.Message); }
                }
            }
        }

        public void UpdateDesktopView()
        {
            try { NativeMethods.SHChangeNotify(0x00001000, 0x0005, Desktop, IntPtr.Zero); }
            catch (Exception e) { WriteLog("No se puede notificar al escritorio: " + e.Message); }
        }

        // ---- Legacy v23.3 migration ----------------------------------------------------------

        public bool IsLegacyShortcut(string path)
        {
            // Exact output of v23.3, which had no ownership marker: "<label> (X).lnk" -> explorer.exe X:\.
            Match match = LegacyNamePattern.Match(Path.GetFileName(path));
            if (!match.Success) return false;
            string root = match.Groups[1].Value + ":\\";
            if ((File.GetAttributes(path) & FileAttributes.ReparsePoint) != 0) return false;
            object shortcut = null;
            try
            {
                shortcut = OpenShortcut(path);
                return SamePath(GetComProperty(shortcut, "TargetPath"), ExplorerPath) &&
                    string.Equals(GetComProperty(shortcut, "Arguments"), root, StringComparison.Ordinal) &&
                    LegacyIconPattern.IsMatch(GetComProperty(shortcut, "IconLocation")) &&
                    GetComProperty(shortcut, "Description").Length == 0 &&
                    GetComProperty(shortcut, "WorkingDirectory").Length == 0 &&
                    GetComProperty(shortcut, "Hotkey").Length == 0;
            }
            finally { ReleaseCom(shortcut); }
        }

        public void RemoveLegacyShortcuts()
        {
            string marker = Path.Combine(StateDirectory, "legacy-v23.done");
            if (File.Exists(marker)) return;
            bool complete = true;
            bool removed = false;
            try
            {
                foreach (string file in Directory.GetFiles(Desktop, "*.lnk"))
                {
                    try
                    {
                        if (IsLegacyShortcut(file))
                        {
                            ForceDelete(file);
                            removed = true;
                        }
                    }
                    catch (Exception e) { complete = false; WriteLog("No se puede migrar el acceso " + Path.GetFileName(file) + ": " + e.Message); }
                }
                // Once per user: an identical shortcut made later by hand is left alone.
                if (complete) File.WriteAllText(marker, "");
            }
            catch (Exception e) { WriteLog("No se pueden migrar los accesos de la versión anterior: " + e.Message); }
            if (removed) UpdateDesktopView();
        }

        // ---- Drives --------------------------------------------------------------------------

        public static string GetSafeLabel(string label)
        {
            string result = WhitespacePattern.Replace(IllegalLabelPattern.Replace(label ?? "", "_"), " ");
            result = result.Trim().TrimEnd('.');
            if (result.Length > 80) result = result.Substring(0, 80).TrimEnd(' ', '.');
            if (string.IsNullOrWhiteSpace(result)) return "Unidad";
            return result;
        }

        public DriveSnapshot GetDriveSnapshot()
        {
            var drives = new List<DriveSource>();
            try
            {
                foreach (DriveInfo drive in DriveInfo.GetDrives()) drives.Add(new SystemDrive(drive));
            }
            catch (Exception e)
            {
                WriteLog("No se pueden enumerar las unidades: " + e.Message);
                var failed = new DriveSnapshot();
                failed.Available = false;
                return failed;
            }
            return GetDriveSnapshot(drives);
        }

        public static bool DrivesChanged(DriveSnapshot previous, IList<DriveSource> drives)
        {
            if (previous == null || !previous.Available || previous.Drives.Count != drives.Count) return true;
            foreach (DriveSource drive in drives)
            {
                DriveEntry entry;
                if (!previous.Drives.TryGetValue(drive.Name, out entry)) return true;
                if (entry.MediaReady.HasValue && entry.MediaReady.Value != drive.IsReady) return true;
            }
            return false;
        }

        public DriveSnapshot GetDriveSnapshot(IList<DriveSource> drives)
        {
            var snapshot = new DriveSnapshot();
            foreach (DriveSource drive in drives)
            {
                string root = null;
                try
                {
                    root = drive.Name.ToUpperInvariant();
                    if (!RootPattern.IsMatch(root)) continue;
                    var entry = new DriveEntry("Excluded", "");
                    snapshot.Drives[root] = entry;
                    string type = drive.TypeName;
                    if (SamePath(root, SystemRoot) || !(SameText(type, "Removable") || SameText(type, "Fixed"))) continue;
                    bool ready = drive.IsReady;
                    if (!ready || SameText(type, "Removable")) entry.MediaReady = ready;
                    if (!ready)
                    {
                        int count;
                        NotReadyCounts.TryGetValue(root, out count);
                        NotReadyCounts[root] = count = Math.Min(3, count + 1);
                        if (count < 3) entry.State = "Unknown";
                        continue;
                    }
                    NotReadyCounts.Remove(root);
                    string label = drive.ReadVolumeLabel() ?? "";
                    if (SameText(label, "VTOYEFI")) continue;
                    entry.State = "Active";
                    entry.Label = label;
                }
                catch (Exception e)
                {
                    if (!string.IsNullOrEmpty(root)) snapshot.Drives[root] = new DriveEntry("Unknown", "");
                    else snapshot.Available = false;
                    WriteLog("No se puede leer la unidad " + root + ": " + e.Message);
                }
            }
            foreach (string root in new List<string>(NotReadyCounts.Keys))
            {
                if (!snapshot.Drives.ContainsKey(root)) NotReadyCounts.Remove(root);
            }
            return snapshot;
        }

        // ---- Ownership -----------------------------------------------------------------------

        public bool IsOwnedShortcut(ShortcutRecord record)
        {
            if (!IsValidRecord(record) || !File.Exists(record.Path)) return false;
            object shortcut = null;
            try
            {
                if (IsSymbolicLinkOrJunction(record.Path)) return false;
                if (!SameText(HashFile(record.Path), record.Hash)) return false;
                shortcut = OpenShortcut(record.Path);
                return string.Equals(GetComProperty(shortcut, "Description"), OwnerMarker + record.Token, StringComparison.Ordinal) &&
                    SamePath(GetComProperty(shortcut, "TargetPath"), ExplorerPath) &&
                    string.Equals(GetComProperty(shortcut, "Arguments"), record.Root, StringComparison.Ordinal);
            }
            catch (Exception e) { WriteLog("No se puede comprobar el acceso " + record.Path + ": " + e.Message); throw; }
            finally { ReleaseCom(shortcut); }
        }

        public static string GetFileStamp(string path)
        {
            var info = new FileInfo(path);
            if (!info.Exists) return null;
            return info.Length.ToString(CultureInfo.InvariantCulture) + "|" + info.LastWriteTimeUtc.Ticks.ToString(CultureInfo.InvariantCulture);
        }

        public bool IsKnownShortcut(ShortcutRecord record)
        {
            // Steady state: a file unchanged since its full verification keeps its ownership without
            // re-hashing. Removal always calls IsOwnedShortcut, so a stamp never authorizes a deletion.
            string key = record.Path + "|" + record.Token;
            string before = GetFileStamp(record.Path);
            string stamp;
            if (before != null && Stamps.TryGetValue(key, out stamp) && stamp == before) return true;
            Stamps.Remove(key);
            if (!IsOwnedShortcut(record)) return false;
            if (GetFileStamp(record.Path) == before) Stamps[key] = before;
            return true;
        }

        public string GetShortcutPath(string label, string root)
        {
            string stem = GetSafeLabel(label) + " (" + root.Substring(0, 1) + ")";
            for (int index = 0; index < 100; index++)
            {
                string suffix = index == 0 ? "" : index == 1 ? " [USBLinker]" : " [USBLinker " + index.ToString(CultureInfo.InvariantCulture) + "]";
                string path = Path.Combine(Desktop, stem + suffix + ".lnk");
                if (!File.Exists(path) && !Directory.Exists(path)) return path;
                foreach (ShortcutRecord record in Records)
                {
                    if (SamePath(record.Path, path) && SamePath(record.Root, root) && IsKnownShortcut(record)) return path;
                }
            }
            throw new IOException("No hay un nombre de acceso libre después de 100 intentos.");
        }

        public ShortcutRecord NewManagedShortcut(string path, string root, string label)
        {
            string token = Guid.NewGuid().ToString("D");
            string temporary = Path.Combine(StateDirectory, token + ".lnk");
            object shortcut = null;
            try
            {
                shortcut = OpenShortcut(temporary);
                SetComProperty(shortcut, "TargetPath", ExplorerPath);
                SetComProperty(shortcut, "Arguments", root);
                SetComProperty(shortcut, "Description", OwnerMarker + token);
                SetComProperty(shortcut, "IconLocation", IconLocation);
                shortcut.GetType().InvokeMember("Save", BindingFlags.InvokeMethod, null, shortcut, null);
                ReleaseCom(shortcut);
                shortcut = null;
                var record = new ShortcutRecord();
                record.Path = path;
                record.Root = root;
                record.Label = label;
                record.Token = token;
                record.Hash = HashFile(temporary);
                if (!IsValidRecord(record)) throw new InvalidOperationException("Destino de acceso inválido.");
                List<ShortcutRecord> previous = Records;
                var next = new List<ShortcutRecord>();
                foreach (ShortcutRecord existing in Records) if (!SamePath(existing.Path, path)) next.Add(existing);
                next.Add(record);
                Records = next;
                try { SaveState(); }
                catch { Records = previous; throw; }
                // File.Move never replaces a colliding file, including one created after the check.
                File.Move(temporary, path);
                DesktopChanged = true;
                return record;
            }
            finally
            {
                ReleaseCom(shortcut);
                if (File.Exists(temporary)) File.Delete(temporary);
            }
        }

        public bool RemoveOwnedShortcut(ShortcutRecord record)
        {
            try
            {
                if (IsOwnedShortcut(record))
                {
                    ForceDelete(record.Path);
                    DesktopChanged = true;
                }
                // A changed file belongs to the user now; forget it without deleting it.
                Stamps.Remove(record.Path + "|" + record.Token);
                var next = new List<ShortcutRecord>();
                foreach (ShortcutRecord existing in Records) if (!SamePath(existing.Path, record.Path)) next.Add(existing);
                Records = next;
                StateDirty = true;
                return true;
            }
            catch (Exception e) { WriteLog("No se puede retirar el acceso " + record.Path + ": " + e.Message); return false; }
        }

        // ---- Reconciliation ------------------------------------------------------------------

        public bool Reconcile()
        {
            return Reconcile(GetDriveSnapshot());
        }

        public bool Reconcile(DriveSnapshot snapshot)
        {
            NeedsRetry = false;
            DesktopChanged = false;
            if (!snapshot.Available) { NeedsRetry = true; return false; }
            if (!Directory.Exists(Desktop))
            {
                WriteLog("El escritorio no está disponible: " + Desktop);
                NeedsRetry = true;
                return false;
            }
            RemoveLegacyShortcuts();
            var desired = NewSet();
            var completed = NewSet();
            var roots = new List<string>(snapshot.Drives.Keys);
            roots.Sort(StringComparer.OrdinalIgnoreCase);
            foreach (string root in roots)
            {
                DriveEntry entry = snapshot.Drives[root];
                if (SameText(entry.State, "Unknown")) { NeedsRetry = true; continue; }
                if (!SameText(entry.State, "Active")) continue;
                try
                {
                    string path = GetShortcutPath(entry.Label, root);
                    ShortcutRecord record = null;
                    foreach (ShortcutRecord candidate in Records)
                    {
                        if (SamePath(candidate.Path, path) && SamePath(candidate.Root, root)) { record = candidate; break; }
                    }
                    if (record != null && Published.ContainsKey(record.Path) && !File.Exists(record.Path))
                    {
                        // Deleted by the user while the drive stayed connected: honoured until the drive returns.
                    }
                    else if (record == null || !IsKnownShortcut(record)) record = NewManagedShortcut(path, root, entry.Label);
                    Published[record.Path] = root;
                    desired[record.Path] = true;
                    completed[root] = true;
                }
                catch (Exception e) { WriteLog("No se puede crear el acceso de " + root + ": " + e.Message); NeedsRetry = true; }
            }
            foreach (ShortcutRecord record in new List<ShortcutRecord>(Records))
            {
                if (IsPending(snapshot, record.Root, completed)) continue;
                if (!desired.ContainsKey(record.Path) && !RemoveOwnedShortcut(record)) NeedsRetry = true;
            }
            foreach (string path in new List<string>(Published.Keys))
            {
                if (desired.ContainsKey(path) || IsPending(snapshot, Published[path], completed)) continue;
                Published.Remove(path);
            }
            if (StateDirty)
            {
                try { SaveState(); }
                catch (Exception e) { WriteLog("No se puede guardar el manifiesto: " + e.Message); NeedsRetry = true; }
            }
            if (DesktopChanged) UpdateDesktopView();
            return !NeedsRetry;
        }

        // A drive whose state is unknown, or whose shortcut could not be settled, keeps its records.
        private static bool IsPending(DriveSnapshot snapshot, string root, Dictionary<string, bool> completed)
        {
            DriveEntry entry;
            if (root == null || !snapshot.Drives.TryGetValue(root, out entry)) return false;
            return SameText(entry.State, "Unknown") || (SameText(entry.State, "Active") && !completed.ContainsKey(root));
        }

        // ---- Helpers -------------------------------------------------------------------------

        // HashSet lives in System.Core; a dictionary keeps that assembly from loading at all.
        private static Dictionary<string, bool> NewSet() { return new Dictionary<string, bool>(StringComparer.OrdinalIgnoreCase); }

        private static bool SamePath(string left, string right) { return string.Equals(left, right, StringComparison.OrdinalIgnoreCase); }
        private static bool SameText(string left, string right) { return string.Equals(left, right, StringComparison.OrdinalIgnoreCase); }

        private static void ForceDelete(string path)
        {
            // Same effect as Remove-Item -Force: a read-only attribute does not block removal.
            FileAttributes attributes = File.GetAttributes(path);
            if ((attributes & FileAttributes.ReadOnly) != 0) File.SetAttributes(path, attributes & ~FileAttributes.ReadOnly);
            File.Delete(path);
        }

        private static bool IsSymbolicLinkOrJunction(string path)
        {
            // Same test as PowerShell's LinkType: other reparse points (cloud placeholders) are files.
            if ((File.GetAttributes(path) & FileAttributes.ReparsePoint) == 0) return false;
            NativeMethods.WIN32_FIND_DATA data;
            IntPtr handle = NativeMethods.FindFirstFileW(path, out data);
            if (handle == NativeMethods.InvalidHandle) throw new Win32Exception(Marshal.GetLastWin32Error());
            NativeMethods.FindClose(handle);
            return data.dwReserved0 == 0xA000000C || data.dwReserved0 == 0xA0000003;
        }

        public static string HashFile(string path)
        {
            byte[] data;
            int length;
            using (var stream = new FileStream(path, FileMode.Open, FileAccess.Read, FileShare.Read))
            {
                if (stream.Length > MaxShortcutBytes) return null;
                data = new byte[stream.Length];
                length = 0;
                int read;
                while (length < data.Length && (read = stream.Read(data, length, data.Length - length)) > 0) length += read;
            }
            // BCRYPT_SHA256_ALG_HANDLE: Windows' own SHA-256, without loading .NET cryptography (~6 MB).
            byte[] hash = new byte[32];
            int status = NativeMethods.BCryptHash(new IntPtr(0x41), null, 0, data, length, hash, hash.Length);
            if (status != 0) throw new InvalidOperationException("BCryptHash falló: 0x" + status.ToString("X8", CultureInfo.InvariantCulture));
            var hex = new StringBuilder(64);
            foreach (byte value in hash) hex.Append(value.ToString("X2", CultureInfo.InvariantCulture));
            return hex.ToString();
        }

        private object Shell
        {
            get
            {
                if (shell == null) shell = Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell", true));
                return shell;
            }
        }

        private object OpenShortcut(string path)
        {
            object instance = Shell;
            return instance.GetType().InvokeMember("CreateShortcut", BindingFlags.InvokeMethod, null, instance, new object[] { path });
        }

        private static string GetComProperty(object target, string name)
        {
            object value = target.GetType().InvokeMember(name, BindingFlags.GetProperty, null, target, null);
            return value == null ? "" : Convert.ToString(value, CultureInfo.InvariantCulture);
        }

        private static void SetComProperty(object target, string name, string value)
        {
            target.GetType().InvokeMember(name, BindingFlags.SetProperty, null, target, new object[] { value });
        }

        private static void ReleaseCom(object target)
        {
            if (target != null && Marshal.IsComObject(target)) Marshal.FinalReleaseComObject(target);
        }
    }

    // Minimal JSON for the fixed manifest schema; reads what ConvertTo-Json writes in PowerShell 5.1.
    public static class Json
    {
        public static string Quote(string value)
        {
            if (value == null) return "null";
            var text = new StringBuilder(value.Length + 2);
            text.Append('"');
            foreach (char c in value)
            {
                switch (c)
                {
                    case '"': text.Append("\\\""); break;
                    case '\\': text.Append("\\\\"); break;
                    case '\n': text.Append("\\n"); break;
                    case '\r': text.Append("\\r"); break;
                    case '\t': text.Append("\\t"); break;
                    case '\b': text.Append("\\b"); break;
                    case '\f': text.Append("\\f"); break;
                    default:
                        if (c < 0x20) text.Append("\\u").Append(((int)c).ToString("x4", CultureInfo.InvariantCulture));
                        else text.Append(c);
                        break;
                }
            }
            return text.Append('"').ToString();
        }

        public static object Parse(string text)
        {
            var parser = new Parser(text.TrimStart('\uFEFF'));
            object value = parser.ParseValue(0);
            parser.SkipWhitespace();
            if (!parser.AtEnd) throw new FormatException("JSON con datos sobrantes.");
            return value;
        }

        public static string GetString(Dictionary<string, object> item, string key)
        {
            object value;
            if (item == null || !item.TryGetValue(key, out value) || value == null) return null;
            return value as string ?? Convert.ToString(value, CultureInfo.InvariantCulture);
        }

        // PowerShell wraps a single object in @(); accept both shapes.
        public static List<object> AsList(object value)
        {
            var list = value as List<object>;
            if (list != null) return list;
            list = new List<object>();
            list.Add(value);
            return list;
        }

        private sealed class Parser
        {
            private readonly string text;
            private int position;

            public Parser(string text) { this.text = text; }
            public bool AtEnd { get { return position >= text.Length; } }

            public void SkipWhitespace()
            {
                while (position < text.Length && (text[position] == ' ' || text[position] == '\t' || text[position] == '\r' || text[position] == '\n')) position++;
            }

            public object ParseValue(int depth)
            {
                if (depth > 32) throw new FormatException("JSON demasiado anidado.");
                SkipWhitespace();
                if (AtEnd) throw new FormatException("JSON incompleto.");
                char c = text[position];
                if (c == '{')
                {
                    position++;
                    var item = new Dictionary<string, object>(StringComparer.OrdinalIgnoreCase);
                    SkipWhitespace();
                    if (Take('}')) return item;
                    while (true)
                    {
                        SkipWhitespace();
                        string key = ParseString();
                        SkipWhitespace();
                        Expect(':');
                        item[key] = ParseValue(depth + 1);
                        SkipWhitespace();
                        if (Take(',')) continue;
                        Expect('}');
                        return item;
                    }
                }
                if (c == '[')
                {
                    position++;
                    var list = new List<object>();
                    SkipWhitespace();
                    if (Take(']')) return list;
                    while (true)
                    {
                        list.Add(ParseValue(depth + 1));
                        SkipWhitespace();
                        if (Take(',')) continue;
                        Expect(']');
                        return list;
                    }
                }
                if (c == '"') return ParseString();
                if (TakeWord("true")) return true;
                if (TakeWord("false")) return false;
                if (TakeWord("null")) return null;
                int start = position;
                while (position < text.Length && "+-0123456789.eE".IndexOf(text[position]) >= 0) position++;
                if (start == position) throw new FormatException("JSON no válido en la posición " + start.ToString(CultureInfo.InvariantCulture) + ".");
                return double.Parse(text.Substring(start, position - start), NumberStyles.Float, CultureInfo.InvariantCulture);
            }

            private string ParseString()
            {
                Expect('"');
                var value = new StringBuilder();
                while (true)
                {
                    if (AtEnd) throw new FormatException("Cadena JSON sin cerrar.");
                    char c = text[position++];
                    if (c == '"') return value.ToString();
                    if (c != '\\') { value.Append(c); continue; }
                    if (AtEnd) throw new FormatException("Cadena JSON sin cerrar.");
                    char escape = text[position++];
                    switch (escape)
                    {
                        case '"': case '\\': case '/': value.Append(escape); break;
                        case 'b': value.Append('\b'); break;
                        case 'f': value.Append('\f'); break;
                        case 'n': value.Append('\n'); break;
                        case 'r': value.Append('\r'); break;
                        case 't': value.Append('\t'); break;
                        case 'u':
                            if (position + 4 > text.Length) throw new FormatException("Escape JSON incompleto.");
                            value.Append((char)int.Parse(text.Substring(position, 4), NumberStyles.AllowHexSpecifier, CultureInfo.InvariantCulture));
                            position += 4;
                            break;
                        default: throw new FormatException("Escape JSON no válido.");
                    }
                }
            }

            private bool Take(char c)
            {
                if (position < text.Length && text[position] == c) { position++; return true; }
                return false;
            }

            private void Expect(char c)
            {
                if (!Take(c)) throw new FormatException("Se esperaba '" + c + "' en la posición " + position.ToString(CultureInfo.InvariantCulture) + ".");
            }

            private bool TakeWord(string word)
            {
                if (string.CompareOrdinal(text, position, word, 0, word.Length) != 0) return false;
                position += word.Length;
                return true;
            }
        }
    }

    // Hidden top-level window: volume arrival and removal are broadcast to top-level windows only,
    // so a message-only window would never see them. No WMI subscription and no polling thread.
    internal sealed class DeviceWindow : IDisposable
    {
        private const string ClassName = "WinSlim.USBLinker.DeviceWindow";
        private static NativeMethods.WndProc procedure; // Rooted so the GC never collects the callback.
        private static DeviceWindow current;
        private readonly IntPtr instance;
        private IntPtr handle;
        public bool VolumeChanged;
        public bool Resumed;
        public bool SessionEnding;

        public DeviceWindow()
        {
            current = this;
            procedure = WindowProcedure;
            instance = NativeMethods.GetModuleHandleW(null);
            var windowClass = new NativeMethods.WNDCLASSEX();
            windowClass.cbSize = (uint)Marshal.SizeOf(typeof(NativeMethods.WNDCLASSEX));
            windowClass.lpfnWndProc = procedure;
            windowClass.hInstance = instance;
            windowClass.lpszClassName = ClassName;
            if (NativeMethods.RegisterClassExW(ref windowClass) == 0)
            {
                int error = Marshal.GetLastWin32Error();
                if (error != 1410) throw new Win32Exception(error); // ERROR_CLASS_ALREADY_EXISTS after a retry.
            }
            handle = NativeMethods.CreateWindowExW(0x00000080 /* WS_EX_TOOLWINDOW */, ClassName, "WinSlim USBLinker", 0, 0, 0, 0, 0,
                IntPtr.Zero, IntPtr.Zero, instance, IntPtr.Zero);
            if (handle == IntPtr.Zero) throw new Win32Exception(Marshal.GetLastWin32Error());
        }

        public bool TakeVolumeChange()
        {
            bool changed = VolumeChanged;
            VolumeChanged = false;
            return changed;
        }

        public void Wait(int milliseconds)
        {
            NativeMethods.MsgWaitForMultipleObjectsEx(0, IntPtr.Zero, (uint)milliseconds, 0x04FF /* QS_ALLINPUT */, 0x0004 /* MWMO_INPUTAVAILABLE */);
            Pump();
        }

        public void Pump()
        {
            NativeMethods.MSG message;
            while (NativeMethods.PeekMessageW(out message, IntPtr.Zero, 0, 0, 0x0001 /* PM_REMOVE */))
            {
                if (message.message == 0x0012 /* WM_QUIT */) SessionEnding = true;
                else NativeMethods.DispatchMessageW(ref message);
            }
        }

        private static IntPtr WindowProcedure(IntPtr window, uint message, IntPtr wParam, IntPtr lParam)
        {
            try
            {
                DeviceWindow self = current;
                if (self != null)
                {
                    if (message == 0x0219 /* WM_DEVICECHANGE */)
                    {
                        long code = wParam.ToInt64();
                        // DBT_DEVICEARRIVAL / DBT_DEVICEREMOVECOMPLETE for DBT_DEVTYP_VOLUME (media included).
                        if ((code == 0x8000 || code == 0x8004) && lParam != IntPtr.Zero && Marshal.ReadInt32(lParam, 4) == 2) self.VolumeChanged = true;
                        return new IntPtr(1);
                    }
                    if (message == 0x0218 && wParam.ToInt64() == 18) // WM_POWERBROADCAST, PBT_APMRESUMEAUTOMATIC
                    {
                        self.Resumed = true;
                        return new IntPtr(1);
                    }
                    if (message == 0x0011 /* WM_QUERYENDSESSION */) return new IntPtr(1);
                    if (message == 0x0016 /* WM_ENDSESSION */)
                    {
                        if (wParam != IntPtr.Zero) self.SessionEnding = true;
                        return IntPtr.Zero;
                    }
                    if (message == 0x0010 /* WM_CLOSE */)
                    {
                        // taskkill without /F: stop cleanly instead of losing the window and its events.
                        self.SessionEnding = true;
                        return IntPtr.Zero;
                    }
                }
            }
            catch { }
            return NativeMethods.DefWindowProcW(window, message, wParam, lParam);
        }

        public void Dispose()
        {
            if (handle != IntPtr.Zero) { NativeMethods.DestroyWindow(handle); handle = IntPtr.Zero; }
            NativeMethods.UnregisterClassW(ClassName, instance);
            if (current == this) current = null;
        }
    }

    // Monotonic milliseconds. The first event bounds a burst. Full passes also satisfy the probe.
    public sealed class MonitorSchedule
    {
        private static readonly int[] Backoff = { 1000, 2000, 5000, 15000, 30000, 60000 };
        private int failures;
        private int settling;
        public long NextFull { get; private set; }
        public long NextProbe { get; private set; }
        public long NextDue { get { return Math.Min(NextFull, NextProbe); } }

        public void Changed(long now, bool resumed)
        {
            NextFull = Math.Min(NextFull, now + (resumed ? 0 : 500));
            failures = 0;
            settling = 2;
        }

        public void Completed(long now, bool full, bool success)
        {
            if (!success)
            {
                NextFull = Math.Min(full ? long.MaxValue : NextFull, now + Backoff[failures]);
                failures = Math.Min(failures + 1, Backoff.Length - 1);
                NextProbe = NextFull;
                return;
            }
            failures = 0;
            if (full) NextFull = now + 300000;
            // A successful notification can precede mounting. Bound the follow-up probes.
            NextProbe = now + (settling == 2 ? 2000 : settling == 1 ? 5000 : 60000);
            if (settling > 0) settling--;
        }
    }

    internal static class Program
    {

        [STAThread]
        private static int Main()
        {
            string sid;
            using (WindowsIdentity identity = WindowsIdentity.GetCurrent()) sid = identity.User.Value;
            Mutex mutex = null;
            bool ownsMutex = false;
            try
            {
                // Same name as the PowerShell monitor: only one engine can serve a user.
                mutex = new Mutex(false, "Global\\WinSlim.USBLinker." + sid);
                try { ownsMutex = mutex.WaitOne(0); }
                catch (AbandonedMutexException) { ownsMutex = true; }
                if (!ownsMutex) return 0; // Another instance already serves this user.
                // Failures are retried here, as the PowerShell launcher did, instead of relying on how
                // Task Scheduler treats exit codes.
                for (int attempt = 1; ; attempt++)
                {
                    int result = Run(sid);
                    if (result == 0 || attempt == 4) return result;
                    Thread.Sleep(60000);
                }
            }
            catch { return 1; }
            finally
            {
                if (ownsMutex) mutex.ReleaseMutex();
                if (mutex != null) mutex.Dispose();
            }
        }

        private static int Run(string sid)
        {
            string desktop = Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory);
            string stateDirectory = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"WinSlim\USBLinker");
            Monitor monitor = null;
            DeviceWindow window = null;
            try
            {
                monitor = new Monitor(desktop, stateDirectory);
                Directory.CreateDirectory(stateDirectory);
                if (string.IsNullOrWhiteSpace(desktop)) throw new InvalidOperationException("No se pudo localizar el escritorio del usuario.");
                window = new DeviceWindow();
                window.Pump(); // Ends the launch feedback cursor as soon as possible.
                try { monitor.ClearStaleTemporaryFiles(); }
                catch (Exception e) { monitor.WriteLog("No se pueden revisar los temporales: " + e.Message); }
                monitor.Records = monitor.ReadState();
                DateTime started = DateTime.UtcNow;
                var clock = System.Diagnostics.Stopwatch.StartNew();
                var schedule = new MonitorSchedule();
                DriveSnapshot previous = null;
                bool statusWritten = false;
                while (!window.SessionEnding)
                {
                    long now = clock.ElapsedMilliseconds;
                    if (window.TakeVolumeChange() || window.Resumed)
                    {
                        schedule.Changed(now, window.Resumed);
                        window.Resumed = false;
                    }
                    if (now >= schedule.NextDue)
                    {
                        bool full = now >= schedule.NextFull;
                        bool success = false;
                        try
                        {
                            var drives = new List<DriveSource>();
                            foreach (DriveInfo drive in DriveInfo.GetDrives()) drives.Add(new SystemDrive(drive));
                            if (!full && Monitor.DrivesChanged(previous, drives))
                            {
                                schedule.Changed(now, false);
                                full = true;
                            }
                            if (full)
                            {
                                previous = monitor.GetDriveSnapshot(drives);
                                success = monitor.Reconcile(previous);
                                if (!statusWritten)
                                {
                                    monitor.WriteReady(sid, started);
                                    statusWritten = true;
                                }
                            }
                            else success = true;
                        }
                        catch (Exception e) { monitor.WriteLog("No se pueden comprobar las unidades: " + e.Message); success = false; }
                        schedule.Completed(clock.ElapsedMilliseconds, full, success);
                    }
                    long wait = schedule.NextDue - clock.ElapsedMilliseconds;
                    if (wait > 0) window.Wait((int)wait);
                    else window.Pump();
                }
                return 0;
            }
            catch (Exception e)
            {
                if (monitor != null) monitor.WriteLog("Error fatal: " + e.Message);
                return 1;
            }
            finally
            {
                if (window != null) window.Dispose();
                if (monitor != null)
                {
                    try { if (File.Exists(monitor.ReadyPath)) File.Delete(monitor.ReadyPath); } catch { }
                    monitor.Dispose();
                }
            }
        }
    }

    internal static class NativeMethods
    {
        public static readonly IntPtr InvalidHandle = new IntPtr(-1);

        public delegate IntPtr WndProc(IntPtr window, uint message, IntPtr wParam, IntPtr lParam);

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        public struct WNDCLASSEX
        {
            public uint cbSize;
            public uint style;
            public WndProc lpfnWndProc;
            public int cbClsExtra;
            public int cbWndExtra;
            public IntPtr hInstance;
            public IntPtr hIcon;
            public IntPtr hCursor;
            public IntPtr hbrBackground;
            public string lpszMenuName;
            public string lpszClassName;
            public IntPtr hIconSm;
        }

        [StructLayout(LayoutKind.Sequential)]
        public struct MSG
        {
            public IntPtr hwnd;
            public uint message;
            public IntPtr wParam;
            public IntPtr lParam;
            public uint time;
            public int ptX;
            public int ptY;
        }

        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        public struct WIN32_FIND_DATA
        {
            public uint dwFileAttributes;
            public System.Runtime.InteropServices.ComTypes.FILETIME ftCreationTime;
            public System.Runtime.InteropServices.ComTypes.FILETIME ftLastAccessTime;
            public System.Runtime.InteropServices.ComTypes.FILETIME ftLastWriteTime;
            public uint nFileSizeHigh;
            public uint nFileSizeLow;
            public uint dwReserved0;
            public uint dwReserved1;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)] public string cFileName;
            [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 14)] public string cAlternateFileName;
        }

        [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern ushort RegisterClassExW(ref WNDCLASSEX windowClass);

        [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern bool UnregisterClassW(string className, IntPtr instance);

        [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern IntPtr CreateWindowExW(uint exStyle, string className, string windowName, uint style,
            int x, int y, int width, int height, IntPtr parent, IntPtr menu, IntPtr instance, IntPtr parameter);

        [DllImport("user32.dll")]
        public static extern bool DestroyWindow(IntPtr window);

        [DllImport("user32.dll")]
        public static extern IntPtr DefWindowProcW(IntPtr window, uint message, IntPtr wParam, IntPtr lParam);

        [DllImport("user32.dll")]
        public static extern bool PeekMessageW(out MSG message, IntPtr window, uint filterMin, uint filterMax, uint remove);

        [DllImport("user32.dll")]
        public static extern IntPtr DispatchMessageW(ref MSG message);

        [DllImport("user32.dll")]
        public static extern uint MsgWaitForMultipleObjectsEx(uint count, IntPtr handles, uint milliseconds, uint wakeMask, uint flags);

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode)]
        public static extern IntPtr GetModuleHandleW(string moduleName);

        [DllImport("kernel32.dll")]
        public static extern uint GetCurrentProcessId();

        [DllImport("kernel32.dll")]
        public static extern bool ProcessIdToSessionId(uint processId, out uint sessionId);

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        public static extern IntPtr FindFirstFileW(string path, out WIN32_FIND_DATA data);

        [DllImport("kernel32.dll")]
        public static extern bool FindClose(IntPtr handle);

        [DllImport("shell32.dll", CharSet = CharSet.Unicode)]
        public static extern void SHChangeNotify(int eventId, uint flags, string path, IntPtr item2);

        [DllImport("bcrypt.dll")]
        public static extern int BCryptHash(IntPtr algorithm, byte[] secret, int secretLength, byte[] input, int inputLength, byte[] output, int outputLength);
    }
}
