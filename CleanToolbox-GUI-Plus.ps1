# ============================================================
#  CleanToolbox-GUI-Plus.ps1
#  Unified WPF GUI: large INSTALL catalog (winget) modeled on
#  Chris Titus Tech's WinUtil applications list (MIT licensed),
#  PLUS DEBLOAT of Store/UWP packages (Remove-AppxPackage).
#
#  All installs go through winget (official, verified sources).
#  All removals use official Appx commands; reversible via Store.
#  Does NOT touch services, Defender, registry, or system files.
#
#  App list adapted from: github.com/ChrisTitusTech/winutil
#  (config/applications.json, MIT License).
#
#  Run in an ELEVATED PowerShell:
#    Set-ExecutionPolicy -Scope Process Bypass -Force
#    .\CleanToolbox-GUI-Plus.ps1
# ============================================================

$admin = ([Security.Principal.WindowsPrincipal] `
    [Security.Principal.WindowsIdentity]::GetCurrent()
  ).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $admin) {
    # Self-elevate: relaunch this same script elevated via the normal
    # Windows UAC prompt. This is standard runas elevation, not a bypass -
    # the user still sees and approves the UAC dialog.
    try {
        $scriptPath = $MyInvocation.MyCommand.Path
        if (-not $scriptPath) {
            Write-Host "Cannot determine script path for elevation. Run from a saved .ps1 file." -ForegroundColor Red
            Read-Host "Press Enter to exit"; exit 1
        }
        # Prefer PowerShell 7 (pwsh) if that's what we're running under, else Windows PowerShell
        $exe = (Get-Process -Id $PID).Path
        if (-not $exe) { $exe = "powershell.exe" }

        $args = @(
            "-NoProfile",
            "-ExecutionPolicy","Bypass",
            "-File", "`"$scriptPath`""
        )
        Start-Process -FilePath $exe -ArgumentList $args -Verb RunAs
    } catch {
        Write-Host "Elevation was cancelled or failed: $($_.Exception.Message)" -ForegroundColor Yellow
    }
    # The elevated copy takes over; this non-elevated instance exits.
    exit
}

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

# ============================================================
#  INSTALL catalog.  Format:  "Label|WingetId"  grouped by category.
#  IDs taken from CTT applications.json (verified winget IDs).
# ============================================================
$Apps = @(
  # ---- Browsers ----
  "Browsers|Brave|Brave.Brave",
  "Browsers|Google Chrome|Google.Chrome",
  "Browsers|Chromium|Hibbiki.Chromium",
  "Browsers|Microsoft Edge|Microsoft.Edge",
  "Browsers|Mozilla Firefox|Mozilla.Firefox",
  "Browsers|Firefox ESR|Mozilla.Firefox.ESR",
  "Browsers|Floorp|Ablaze.Floorp",
  "Browsers|Falkon|KDE.Falkon",
  "Browsers|Opera|Opera.Opera",
  "Browsers|Opera GX|Opera.OperaGX",
  "Browsers|Vivaldi|VivaldiTechnologies.Vivaldi",
  "Browsers|Tor Browser|TorProject.TorBrowser",
  "Browsers|LibreWolf|LibreWolf.LibreWolf",
  "Browsers|Waterfox|Waterfox.Waterfox",

  # ---- Communications ----
  "Communications|Discord|Discord.Discord",
  "Communications|Telegram|Telegram.TelegramDesktop",
  "Communications|Signal|OpenWhisperSystems.Signal",
  "Communications|Ferdium|Ferdium.Ferdium",
  "Communications|Chatterino|ChatterinoTeam.Chatterino",
  "Communications|Beeper|Beeper.Beeper",
  "Communications|Zoom|Zoom.Zoom",
  "Communications|Microsoft Teams|Microsoft.Teams",

  # ---- Development ----
  "Development|Git|Git.Git",
  "Development|GitHub CLI|GitHub.cli",
  "Development|GitHub Desktop|GitHub.GitHubDesktop",
  "Development|Git Extensions|GitExtensionsTeam.GitExtensions",
  "Development|GitKraken|Axosoft.GitKraken",
  "Development|CMake|Kitware.CMake",
  "Development|Clink|chrisant996.Clink",
  "Development|Docker Desktop|Docker.DockerDesktop",
  "Development|Anaconda|Anaconda.Anaconda3",
  "Development|Godot Engine|GodotEngine.GodotEngine",
  "Development|Cursor|Anysphere.Cursor",

  # ---- Document ----
  "Document|Adobe Acrobat Reader|Adobe.Acrobat.Reader.64-bit",
  "Document|Foxit PDF Reader|Foxit.FoxitReader",
  "Document|Foxit PDF Editor|Foxit.PhantomPDF",
  "Document|Calibre|calibre.calibre",
  "Document|Anki|Anki.Anki",
  "Document|AFFiNE|ToEverything.AFFiNE",

  # ---- Games ----
  "Games|Steam|Valve.Steam",
  "Games|Epic Games Launcher|EpicGames.EpicGamesLauncher",
  "Games|EA App|ElectronicArts.EADesktop",
  "Games|GOG Galaxy|GOG.Galaxy",
  "Games|GeForce NOW|Nvidia.GeForceNow",
  "Games|Emulation Station|Emulationstation.Emulationstation",
  "Games|Cemu|Cemu.Cemu",
  "Games|Clone Hero|CloneHeroTeam.CloneHero",

  # ---- Multimedia Tools ----
  "Multimedia|VLC|VideoLAN.VLC",
  "Multimedia|AIMP|AIMP.AIMP",
  "Multimedia|Audacity|Audacity.Audacity",
  "Multimedia|foobar2000|PeterPawlowski.foobar2000",
  "Multimedia|Clementine|Clementine.Clementine",
  "Multimedia|GIMP|GIMP.GIMP.3",
  "Multimedia|Blender|BlenderFoundation.Blender",
  "Multimedia|darktable|darktable.darktable",
  "Multimedia|digiKam|KDE.digikam",
  "Multimedia|FreeCAD|FreeCAD.FreeCAD",
  "Multimedia|Fire Alpaca|FireAlpaca.FireAlpaca",
  "Multimedia|Flameshot|Flameshot.Flameshot",
  "Multimedia|Lightshot|Skillbrains.Lightshot",
  "Multimedia|EarTrumpet|File-New-Project.EarTrumpet",
  "Multimedia|FxSound|FxSound.FxSound",
  "Multimedia|FFmpeg (full)|Gyan.FFmpeg",

  # ---- Microsoft Tools ----
  "Microsoft Tools|Autoruns|Microsoft.Sysinternals.Autoruns",
  "Microsoft Tools|RDCMan|Microsoft.Sysinternals.RDCMan",
  "Microsoft Tools|Azure Data Studio|Microsoft.AzureDataStudio",
  "Microsoft Tools|NTLite|Nlitesoft.NTLite",
  "Microsoft Tools|.NET Runtime 6|Microsoft.DotNet.DesktopRuntime.6",
  "Microsoft Tools|.NET Runtime 7|Microsoft.DotNet.DesktopRuntime.7",
  "Microsoft Tools|.NET Runtime 8|Microsoft.DotNet.DesktopRuntime.8",
  "Microsoft Tools|.NET Runtime 9|Microsoft.DotNet.DesktopRuntime.9",

  # ---- Pro Tools ----
  "Pro Tools|Advanced IP Scanner|Famatech.AdvancedIPScanner",
  "Pro Tools|Angry IP Scanner|angryziber.AngryIPScanner",
  "Pro Tools|EFI Boot Editor|EFIBootEditor.EFIBootEditor",

  # ---- Utilities ----
  "Utilities|7-Zip|7zip.7zip",
  "Utilities|1Password|AgileBits.1Password",
  "Utilities|Bitwarden|Bitwarden.Bitwarden",
  "Utilities|Ente Auth|ente-io.auth-desktop",
  "Utilities|AnyDesk|AnyDesk.AnyDesk",
  "Utilities|Barrier|DebaucheeOpenSourceGroup.Barrier",
  "Utilities|BleachBit|BleachBit.BleachBit",
  "Utilities|Bulk Crap Uninstaller|Klocman.BulkCrapUninstaller",
  "Utilities|Bulk Rename Utility|TGRMNSoftware.BulkRenameUtility",
  "Utilities|Advanced Renamer|HulubuluSoftware.AdvancedRenamer",
  "Utilities|Cryptomator|Cryptomator.Cryptomator",
  "Utilities|CopyQ|hluk.CopyQ",
  "Utilities|Ditto|Ditto.Ditto",
  "Utilities|CPU-Z|CPUID.CPU-Z",
  "Utilities|Crystal Disk Info|CrystalDewWorld.CrystalDiskInfo",
  "Utilities|Crystal Disk Mark|CrystalDewWorld.CrystalDiskMark",
  "Utilities|CapFrameX|CXWorld.CapFrameX",
  "Utilities|Display Driver Uninstaller|Wagnardsoft.DisplayDriverUninstaller",
  "Utilities|DevToys|DevToys-app.DevToys",
  "Utilities|Deluge|DelugeTeam.Deluge",
  "Utilities|Duplicati|Duplicati.Duplicati",
  "Utilities|Dual Monitor Tools|GNE.DualMonitorTools",
  "Utilities|Easy Context Menu|sordum.EasyContextMenu",
  "Utilities|Everything Search|voidtools.Everything",
  "Utilities|Espanso|Espanso.Espanso",
  "Utilities|Flow Launcher|Flow-Launcher.Flow-Launcher",
  "Utilities|F.lux|flux.flux",
  "Utilities|Fastfetch|Fastfetch-cli.Fastfetch",
  "Utilities|fzf|junegunn.fzf",
  "Utilities|Glary Utilities|Glarysoft.GlaryUtilities",
  "Utilities|Alacritty Terminal|Alacritty.Alacritty",
  "Utilities|AutoHotkey|AutoHotkey.AutoHotkey",
  "Utilities|File Converter|AdrienAllard.FileConverter",
  "Utilities|MSI Afterburner|Guru3D.Afterburner",
  "Utilities|Magpie|Blinue.Magpie",
  "Utilities|ExplorerPatcher|valinet.ExplorerPatcher",
  "Utilities|ViVeTool|thebookisclosed.ViVe",
  "Utilities|Nilesoft Shell|Nilesoft.Shell",
  "Utilities|aria2|aria2.aria2",
  "Utilities|yt-dlp|yt-dlp.yt-dlp",

  # ---- AI / Automation ----
  "AI / Automation|ChatGPT|OpenAI.ChatGPT",
  "AI / Automation|Claude|Anthropic.Claude",
  "AI / Automation|DeepL|DeepL.DeepL",
  "AI / Automation|Buzz (transcription)|ChidiWilliams.Buzz",

  # ---- Runtimes ----
  "Runtimes|VC++ Redist x64|Microsoft.VCRedist.2015+.x64",
  "Runtimes|VC++ Redist x86|Microsoft.VCRedist.2015+.x86",
  "Runtimes|DirectX Runtime|Microsoft.DirectX",
  "Runtimes|Java (Temurin 21 JRE)|EclipseAdoptium.Temurin.21.JRE"
)

# Build ordered category -> (label -> id) structure
$InstallCatalog = [ordered]@{}
foreach ($row in $Apps) {
    $parts = $row.Split('|')
    $cat = $parts[0]; $label = $parts[1]; $id = $parts[2]
    if (-not $InstallCatalog.Contains($cat)) { $InstallCatalog[$cat] = [ordered]@{} }
    $InstallCatalog[$cat][$label] = $id
}

# ============================================================
#  DEBLOAT catalog
# ============================================================
$DebloatCatalog = [ordered]@{
  "Bundled games & promos" = @("Microsoft.MicrosoftSolitaireCollection","*CandyCrush*","*Spotify*","*Disney*","*Netflix*","*Facebook*","*Twitter*","*Clipchamp*","Microsoft.GamingApp")
  "Bing / News / Weather"  = @("Microsoft.BingNews","Microsoft.BingWeather","Microsoft.BingSearch","Microsoft.BingFinance","Microsoft.BingSports")
  "Xbox components"        = @("Microsoft.XboxApp","Microsoft.XboxGameOverlay","Microsoft.XboxGamingOverlay","Microsoft.XboxIdentityProvider","Microsoft.XboxSpeechToTextOverlay","Microsoft.Xbox.TCUI")
  "Communication"          = @("MicrosoftTeams","Microsoft.SkypeApp","Microsoft.YourPhone","Microsoft.windowscommunicationsapps")
  "Help / Tips / Cortana"  = @("Microsoft.GetHelp","Microsoft.Getstarted","Microsoft.WindowsFeedbackHub","Microsoft.Windows.Cortana","Microsoft.549981C3F5F10")
  "Media apps (Store)"     = @("Microsoft.ZuneMusic","Microsoft.ZuneVideo","Microsoft.WindowsSoundRecorder")
  "Office / OneNote stubs" = @("Microsoft.MicrosoftOfficeHub","Microsoft.Office.OneNote","Microsoft.OutlookForWindows")
  "Misc (review first)"    = @("Microsoft.People","Microsoft.MicrosoftStickyNotes","Microsoft.WindowsMaps","Microsoft.MixedReality.Portal","Microsoft.Microsoft3DViewer","Microsoft.Print3D")
}

function Get-MatchingPackages {
    param([string[]]$Patterns)
    $found = @()
    foreach ($p in $Patterns) {
        $pkgs = Get-AppxPackage -Name $p -ErrorAction SilentlyContinue
        if ($pkgs) { $found += $pkgs }
    }
    $found | Sort-Object Name -Unique
}

$hasWinget = [bool](Get-Command winget -ErrorAction SilentlyContinue)

# ============================================================
#  XAML
# ============================================================
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Clean Toolbox +" Height="760" Width="640"
        WindowStartupLocation="CenterScreen"
        Background="#FF1E1F2B" FontFamily="Segoe UI">
  <Window.Resources>
    <Style TargetType="CheckBox">
      <Setter Property="Foreground" Value="#FFE8E8F0"/>
      <Setter Property="Margin" Value="4,2,4,2"/>
      <Setter Property="FontSize" Value="12.5"/>
    </Style>
    <Style TargetType="TabItem"><Setter Property="FontSize" Value="14"/><Setter Property="Padding" Value="16,6"/></Style>
  </Window.Resources>
  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <Border Grid.Row="0" Background="#FF2A2B3D" Padding="18,12">
      <StackPanel>
        <TextBlock Text="Clean Toolbox +" Foreground="#FF8AB4F8" FontSize="22" FontWeight="SemiBold"/>
        <TextBlock x:Name="SubText" Text="Full app catalog via winget. Debloat via official Appx commands. All reversible."
                   Foreground="#FFA0A0B8" FontSize="12" Margin="0,4,0,0" TextWrapping="Wrap"/>
      </StackPanel>
    </Border>

    <TextBox x:Name="SearchBox" Grid.Row="1" Margin="12,8,12,0" Padding="8,6"
             Background="#FF2A2B3D" Foreground="White" BorderThickness="0" FontSize="13"
             Tag="Filter apps..."/>

    <TabControl Grid.Row="2" Margin="10" Background="#FF1E1F2B" BorderThickness="0">
      <TabItem Header="Install">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Margin="4"><StackPanel x:Name="PanelInstall"/></ScrollViewer>
      </TabItem>
      <TabItem Header="Debloat">
        <ScrollViewer VerticalScrollBarVisibility="Auto" Margin="4"><StackPanel x:Name="PanelDebloat"/></ScrollViewer>
      </TabItem>
    </TabControl>

    <Border Grid.Row="3" Background="#FF242535" Padding="14,8" Margin="12,0,12,6" CornerRadius="6">
      <TextBlock x:Name="StatusText" Text="Ready." Foreground="#FFB8B8D0" FontSize="12" TextWrapping="Wrap"/>
    </Border>

    <StackPanel Grid.Row="4" Orientation="Horizontal" HorizontalAlignment="Right" Margin="12,0,12,14">
      <Button x:Name="BtnRestore" Content="Restore Point" Width="115" Height="34" Margin="5,0" Background="#FF3A3B52" Foreground="White" BorderThickness="0"/>
      <Button x:Name="BtnRefresh" Content="Refresh" Width="80" Height="34" Margin="5,0" Background="#FF3A3B52" Foreground="White" BorderThickness="0"/>
      <Button x:Name="BtnInstall" Content="Install Selected" Width="135" Height="34" Margin="5,0" Background="#FF4B9E6A" Foreground="White" BorderThickness="0" FontWeight="SemiBold"/>
      <Button x:Name="BtnRemove" Content="Remove Selected" Width="135" Height="34" Margin="5,0" Background="#FFCC4B5C" Foreground="White" BorderThickness="0" FontWeight="SemiBold"/>
    </StackPanel>
  </Grid>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)
$PanelInstall = $window.FindName("PanelInstall")
$PanelDebloat = $window.FindName("PanelDebloat")
$StatusText   = $window.FindName("StatusText")
$SubText      = $window.FindName("SubText")
$SearchBox    = $window.FindName("SearchBox")
$BtnInstall   = $window.FindName("BtnInstall")
$BtnRemove    = $window.FindName("BtnRemove")
$BtnRefresh   = $window.FindName("BtnRefresh")
$BtnRestore   = $window.FindName("BtnRestore")

if (-not $hasWinget) {
    $SubText.Text = "winget NOT found - Install disabled. Get 'App Installer' from Store. Debloat still works."
    $BtnInstall.IsEnabled = $false
}

$script:InstallMap = @{}   # checkbox -> id
$script:InstallRows = @()  # @{cb=..;header=..;label=..} for filtering
$script:DebloatMap = @{}

function Build-InstallTab {
    $PanelInstall.Children.Clear()
    $script:InstallMap = @{}
    $script:InstallRows = @()
    foreach ($cat in $InstallCatalog.Keys) {
        $hdr = New-Object Windows.Controls.TextBlock
        $hdr.Text = $cat; $hdr.Foreground = "#FF4BBE8A"; $hdr.FontWeight = "SemiBold"
        $hdr.FontSize = 14; $hdr.Margin = "4,12,4,4"
        [void]$PanelInstall.Children.Add($hdr)
        $hdrObj = $hdr
        foreach ($label in $InstallCatalog[$cat].Keys) {
            $cb = New-Object Windows.Controls.CheckBox
            $cb.Content = $label
            [void]$PanelInstall.Children.Add($cb)
            $script:InstallMap[$cb] = $InstallCatalog[$cat][$label]
            $script:InstallRows += [pscustomobject]@{ cb=$cb; header=$hdrObj; label=$label }
        }
    }
}

function Apply-Filter {
    param([string]$term)
    $term = $term.Trim().ToLower()
    # Track which headers have any visible child
    $headerVisible = @{}
    foreach ($row in $script:InstallRows) {
        $match = ($term -eq "" -or $row.label.ToLower().Contains($term))
        $row.cb.Visibility = if ($match) { "Visible" } else { "Collapsed" }
        if ($match) { $headerVisible[$row.header] = $true }
    }
    foreach ($row in $script:InstallRows) {
        $row.header.Visibility = if ($headerVisible[$row.header]) { "Visible" } else { "Collapsed" }
    }
}

function Build-DebloatTab {
    $PanelDebloat.Children.Clear()
    $script:DebloatMap = @{}
    $any = $false
    foreach ($cat in $DebloatCatalog.Keys) {
        $pkgs = Get-MatchingPackages -Patterns $DebloatCatalog[$cat]
        if (-not $pkgs -or $pkgs.Count -eq 0) { continue }
        $any = $true
        $hdr = New-Object Windows.Controls.TextBlock
        $hdr.Text = $cat; $hdr.Foreground = "#FFCC6B7C"; $hdr.FontWeight = "SemiBold"
        $hdr.FontSize = 14; $hdr.Margin = "4,12,4,4"
        [void]$PanelDebloat.Children.Add($hdr)
        foreach ($pk in $pkgs) {
            $cb = New-Object Windows.Controls.CheckBox
            $cb.Content = $pk.Name
            [void]$PanelDebloat.Children.Add($cb)
            $script:DebloatMap[$cb] = $pk
        }
    }
    if (-not $any) {
        $tb = New-Object Windows.Controls.TextBlock
        $tb.Text = "No known bloat installed. System looks clean."
        $tb.Foreground = "#FFA0A0B8"; $tb.Margin = "4,12,4,4"
        [void]$PanelDebloat.Children.Add($tb)
    }
}

$SearchBox.Add_TextChanged({ Apply-Filter $SearchBox.Text })

$BtnRefresh.Add_Click({ Build-InstallTab; Build-DebloatTab; Apply-Filter $SearchBox.Text; $StatusText.Text="Refreshed." })

$BtnRestore.Add_Click({
    $StatusText.Text = "Creating System Restore point..."
    $window.Dispatcher.Invoke([action]{}, "Background")
    try {
        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description "Before CleanToolbox" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
        $StatusText.Text = "Restore point created."
    } catch { $StatusText.Text = "Could not create restore point (System Protection may be off)." }
})

$BtnInstall.Add_Click({
    if (-not $hasWinget) { return }
    $ids = @()
    foreach ($cb in $script:InstallMap.Keys) { if ($cb.IsChecked) { $ids += $script:InstallMap[$cb] } }
    if ($ids.Count -eq 0) { $StatusText.Text = "Nothing selected to install."; return }
    $ok=0; $fail=0
    foreach ($id in $ids) {
        $StatusText.Text = "Installing $id ..."
        $window.Dispatcher.Invoke([action]{}, "Background")
        $p = Start-Process -FilePath "winget" -ArgumentList @("install","--id",$id,"-e","--accept-source-agreements","--accept-package-agreements") -Wait -PassThru -WindowStyle Hidden
        if ($p.ExitCode -eq 0) { $ok++ } else { $fail++ }
    }
    $StatusText.Text = "Install done. OK: $ok, failed/skipped: $fail."
})

$BtnRemove.Add_Click({
    $selected = @()
    foreach ($cb in $script:DebloatMap.Keys) { if ($cb.IsChecked) { $selected += $script:DebloatMap[$cb] } }
    if ($selected.Count -eq 0) { $StatusText.Text = "Nothing selected to remove."; return }
    $names = ($selected | ForEach-Object { $_.Name }) -join "`n"
    $confirm = [System.Windows.MessageBox]::Show("Remove these $($selected.Count) package(s) for the current user?`n`n$names","Confirm removal","YesNo","Warning")
    if ($confirm -ne "Yes") { $StatusText.Text="Cancelled."; return }
    $ok=0; $fail=0
    foreach ($pk in $selected) {
        try { Remove-AppxPackage -Package $pk.PackageFullName -ErrorAction Stop; $ok++
              $StatusText.Text="Removed: $($pk.Name)"; $window.Dispatcher.Invoke([action]{}, "Background")
        } catch { $fail++ }
    }
    Build-DebloatTab
    $StatusText.Text = "Debloat done. Removed: $ok, failed: $fail. Some changes apply after restart."
})

Build-InstallTab
Build-DebloatTab
$window.ShowDialog() | Out-Null
