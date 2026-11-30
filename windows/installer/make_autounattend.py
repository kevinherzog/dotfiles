"""Writes autounattend.xml (Windows 11, x64). Deliberately contains NO disk settings:
Windows Setup always asks which drive to install to."""
import pathlib
from xml.sax.saxutils import escape
# Removed. Kept on purpose: Store, Defender/Security, Windows Update, Edge/WebView2, Notepad, Photos, Calculator.
APPS = """Clipchamp.Clipchamp Microsoft.BingNews Microsoft.BingWeather Microsoft.BingSearch Microsoft.Copilot
Microsoft.GetHelp Microsoft.MicrosoftOfficeHub Microsoft.MicrosoftSolitaireCollection
Microsoft.MicrosoftStickyNotes Microsoft.OutlookForWindows Microsoft.People Microsoft.PowerAutomateDesktop
Microsoft.Todos Microsoft.Windows.DevHome Microsoft.WindowsAlarms Microsoft.WindowsFeedbackHub
Microsoft.WindowsMaps Microsoft.YourPhone Microsoft.ZuneMusic Microsoft.ZuneVideo
MicrosoftCorporationII.QuickAssist MicrosoftCorporationII.MicrosoftFamily MSTeams
MicrosoftWindows.Client.WebExperience""".split()
P = r"HKLM\SOFTWARE\Policies\Microsoft" "\\"
D = r"HKU\D\Software\Microsoft\Windows\CurrentVersion" "\\"
def dw(k, n, v): return f'reg add "{k}" /v {n} /t REG_DWORD /d {v} /f'
C = [
 dw(P+r"Windows\DataCollection", "AllowTelemetry", 0),
 dw(P+r"Windows\DataCollection", "DoNotShowFeedbackNotifications", 1),
 dw(P+r"Windows\AdvertisingInfo", "DisabledByGroupPolicy", 1),
 dw(P+r"Windows\CloudContent", "DisableWindowsConsumerFeatures", 1),
 dw(P+r"Windows\System", "EnableActivityFeed", 0),
 dw(P+r"Windows\System", "PublishUserActivities", 0),
 dw(P+r"Windows\WindowsAI", "DisableAIDataAnalysis", 1),
 dw(P+r"Windows\WindowsAI", "AllowRecallEnablement", 0),
 dw(P+r"Windows\OneDrive", "DisableFileSyncNGSC", 1),
 dw(P+"Dsh", "AllowNewsAndInterests", 0),
 "sc config DiagTrack start= disabled",
 r"reg load HKU\D C:\Users\Default\NTUSER.DAT",
 dw(D+"AdvertisingInfo", "Enabled", 0),
 dw(D+"ContentDeliveryManager", "SilentInstalledAppsEnabled", 0),
 dw(D+"ContentDeliveryManager", "SystemPaneSuggestionsEnabled", 0),
 dw(D+"ContentDeliveryManager", "SubscribedContent-338389Enabled", 0),
 dw(D+"Privacy", "TailoredExperiencesWithDiagnosticDataEnabled", 0),
 dw(D+r"Explorer\Advanced", "Start_IrisRecommendations", 0),
 dw(r"HKU\D\Software\Policies\Microsoft\Windows\Explorer", "DisableSearchBoxSuggestions", 1),
 dw(r"HKU\D\Software\Policies\Microsoft\Windows\WindowsCopilot", "TurnOffWindowsCopilot", 1),
 f'cmd /c reg delete "{D}Run" /v OneDriveSetup /f',
 r"reg unload HKU\D",
]
C += [f'powershell -NoProfile -Command "Get-AppxProvisionedPackage -Online | ? DisplayName -eq {a!r} | Remove-AppxProvisionedPackage -Online"' for a in APPS]
assert all(len(c) < 259 for c in C)
cmds = "\n".join(f'    <RunSynchronousCommand wcm:action="add"><Order>{i}</Order><Path>{escape(c)}</Path></RunSynchronousCommand>' for i, c in enumerate(C, 1))
A = 'processorArchitecture="amd64" publicKeyToken="31bf3856ad364e35" language="neutral" versionScope="nonSxS"'
pathlib.Path(__file__).with_name("autounattend.xml").write_text(f'''<?xml version="1.0" encoding="utf-8"?>
<unattend xmlns="urn:schemas-microsoft-com:unattend" xmlns:wcm="http://schemas.microsoft.com/WMIConfig/2002/State">
 <settings pass="specialize">
  <component name="Microsoft-Windows-Deployment" {A}>
   <RunSynchronous>
{cmds}
   </RunSynchronous>
  </component>
 </settings>
 <settings pass="oobeSystem">
  <component name="Microsoft-Windows-Shell-Setup" {A}>
   <TimeZone>W. Europe Standard Time</TimeZone>
   <OOBE><HideEULAPage>false</HideEULAPage><HideOnlineAccountScreens>true</HideOnlineAccountScreens><ProtectYourPC>3</ProtectYourPC></OOBE>
   <UserAccounts><LocalAccounts><LocalAccount wcm:action="add">
    <Name>gamer</Name><Group>Administrators</Group><Password><Value></Value><PlainText>true</PlainText></Password>
   </LocalAccount></LocalAccounts></UserAccounts>
  </component>
 </settings>
</unattend>
''')
print(len(C), "commands, longest", max(map(len, C)))
