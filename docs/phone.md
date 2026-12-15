# Single-phone evidence checklist

Use the same Android phone throughout. Turn on Do Not Disturb, hide personal
notifications and run the debug app. Keep the screen unlocked. Check that
`adb devices` lists one authorized device. Run these commands in PowerShell
from the repository root.

```powershell
New-Item -ItemType Directory -Force docs/screenshots, docs/demo
function Save-NoticeScreen([string]$Name) {
  adb shell screencap -p /sdcard/Download/notice101-$Name.png
  adb pull /sdcard/Download/notice101-$Name.png docs/screenshots/$Name.png
}
Save-NoticeScreen list
```

Use the function again with each name below. See the [debug guide](../README.md)
for how to trigger each state.

| Name | Check before capture |
| --- | --- |
| loading | Reset the demo and capture within five seconds. |
| list | Check the seven unread badge and New labels. |
| expanded | Open the first card in Unread and check the full body stays visible. |
| rollback | Arm a failed save and show the restored count and Retry. |
| bulk | Force a bulk failure and verify the original flags. |
| caught-up | Retry bulk, select Unread and check the message. |
| empty | Turn on Empty response and refresh. |
| error | Launch offline with mobile data and Wi-Fi off. Reconnect and retry. |
| bangla | Check glyphs, time digits and wrapping in বাংলা. |
| dark | Check contrast in dark mode and maximum system text size. |
| exams | Select Exams and open the timetable attachment details. |

Also check that force-closing and reopening preserves a confirmed read but
never a failed save. Confirm that reset retains theme and language. Test
TalkBack status and expanded labels. Compare the list and states with
pages 1 and 2 of the brief.

## Record 30 seconds

Rehearse once. Use English, All and fresh demo data. Start recording and
immediately tap Reset demo data in the already open controls.

```powershell
adb shell screenrecord --time-limit 30 /sdcard/Download/notice101.mp4
adb pull /sdcard/Download/notice101.mp4 docs/demo/notice101.mp4
```

| Seconds | Action |
| --- | --- |
| 0–5 | Show the full skeleton delay. |
| 5–9 | Open Class rescheduled and pause on 6. |
| 9–13 | Enable Fail next save and dismiss the controls. |
| 13–18 | Open Exam reminder and show 5 returning to 6. |
| 18–21 | Tap Retry and pause on 5. |
| 21–26 | Mark all read and select Unread. |
| 26–30 | Hold the caught-up view, then return to All. |

Play the file through and verify duration, readability and privacy. Check every
PNG, add links to the README after capture, and verify reviewer access before
submission. Share the private repository and media only after personal review.
Do not include the PDF, SDK, caches, signing material or build directory.
