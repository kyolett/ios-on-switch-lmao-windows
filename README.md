# iPadOS on a Switch OLED, from Windows

Installs [ios-on-switch-lmao](https://github.com/brunostjohn/ios-on-switch-lmao) without owning a Mac. GitHub's free
hosted Mac compiles the project once. Your Windows PC does the rest: it downloads iPadOS from Apple, builds the system
and writes the SD card.

**This is experimental.** It uses the project author's unmerged installer branch
([pull request #2](https://github.com/brunostjohn/ios-on-switch-lmao/pull/2)), which the author calls not ready. His
notes say the Windows disk code was compiled but not run. `patches/` fixes two bugs found while reading it: Windows
couldn't see an existing iOS or Linux partition on a hekate card, and the installer passed on the wrong partition
number. Back up the whole SD card before you start.

You need a Switch OLED that already boots hekate, an SD card with room for 32 GB or more for iPadOS, 64-bit Windows
with about 24 GB free, and a GitHub account.

## 1. Build the installer (once)

1. On GitHub, create a new **public** repository. Public matters: hosted Macs are free there, and a private
   repository would run out of free minutes.
2. In the new repository choose **uploading an existing file** and drag in everything from this folder, the `.github`
   folder included. Commit.
3. Open **Actions**, pick **Build Windows installer**, then **Run workflow**. Leave it on `ios17`.
4. Wait. Expect hours, possibly most of a day. You can close the page and switch your PC off.
5. Open the finished run and download **switch-ios-windows-ios17** at the bottom.

If a build part fails, open it and read the last lines of the **Build** step. Running the workflow again carries on
from what was already compiled.

The build downloads Microsoft's C++ libraries and accepts their licence terms for you, as the project is set up to do.

## 2. Make the iPadOS partition

Copy everything on the SD card to your PC. In hekate, open **Tools**, then **Partition SD Card**, and make a Linux or
Android partition of 32 GB or more. This erases the card. Copy your files back afterwards, and don't install Linux or
Android.

The installer can also split the card itself without erasing it. That is the riskier route, because it moves your
existing files around with code that hasn't been proven on Windows.

## 3. Install

1. Extract the downloaded zip into a normal folder.
2. Put the SD card in your PC. If Windows offers to format a partition, choose **Cancel**.
3. Run `Check-Card.cmd` and allow administrator rights. It writes nothing. Your card should be listed with its size
   and the partition you made. If the partition is missing, stop here.
4. Run `Start-Installer.cmd`. If SmartScreen objects to the unsigned program, choose
   **More info**, then **Run anyway**.
5. Pick the card, then **Install iPadOS** (not Partition & Install), which writes into the partition you made. Check the card's name and size on
   the last screen before you confirm.
6. Put the card in the Switch. In hekate, open **More Configs** and pick **iOS**. The first boot takes several minutes.

Logs are in `%LOCALAPPDATA%\switch-ios\logs`.
