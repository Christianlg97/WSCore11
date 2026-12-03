// Test doubles for Test-USBLinkerNative.ps1; compiled together with USBLinker\USBLinker.cs.
// Lives outside WSCore and outside the monitor source, so it never ships in the binary.
using System;
using System.IO;

namespace WinSlim.USBLinker.Tests
{
    public sealed class FakeDrive : DriveSource
    {
        public string Root;
        public string Type;
        public string Label;
        public bool Ready;
        public bool FailLabel;

        public FakeDrive(string root, string label, string type, bool ready)
        {
            Root = root;
            Label = label;
            Type = type;
            Ready = ready;
        }

        public override string Name { get { return Root; } }
        public override string TypeName { get { return Type; } }
        public override bool IsReady { get { return Ready; } }

        public override string ReadVolumeLabel()
        {
            if (FailLabel) throw new IOException("Injected label read failure.");
            return Label;
        }
    }

    // Runs a callback right after every successful manifest write, to inject races.
    public sealed class HookedMonitor : Monitor
    {
        public Action AfterSaveState;

        public HookedMonitor(string desktop, string stateDirectory) : base(desktop, stateDirectory) { }

        public override void SaveState()
        {
            base.SaveState();
            if (AfterSaveState != null) AfterSaveState();
        }
    }
}
