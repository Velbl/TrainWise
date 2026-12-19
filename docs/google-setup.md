# Google setup, signing key and publishing

Everything the owner does by hand. Google Cloud project: `TrainWise`, separate from FinWise.

## Clients

| Client | Used by | Settings |
|---|---|---|
| `TrainWise Web` (Web application) | web app, and the Android app as its server client | JavaScript origins `https://velbl.github.io`, `http://localhost`, `http://localhost:8080` |
| `TrainWise Android` (Android) | the app installed with `tool\deploy.ps1` | package `io.github.velbl.trainwise`, SHA-1 `22:7F:FA:71:C8:5F:F4:AD:44:49:CE:8B:11:24:D9:6F:39:EC:36:98` |

The Web client ID is in `lib/services/google_auth_service.dart`. It is public. The client secret isn't used: never commit it. The Android client only has to exist; its ID isn't used in the code.

Enabled APIs: Google Sheets, Google Drive, People. Scopes: `openid`, `email`, `profile`, `drive.file`.

## Signing key

The key is in `C:\Users\<you>\.trainwise-signing` (`trainwise.jks` and `key.properties` with its password). A copy of `key.properties` is in `android/`, ignored by git.

Keep a backup of that folder somewhere safe and private. Without the key, a new version can only be installed after uninstalling the app, which deletes the data on the phone.

## Publishing the web app

1. Create the public GitHub repository `TrainWise` and push `master`.
2. GitHub → Settings → Pages → Source: **GitHub Actions**. Every push to `master` deploys <https://velbl.github.io/TrainWise/>.
3. Google Auth Platform → Branding: home page `https://velbl.github.io/TrainWise/`, privacy policy `https://velbl.github.io/TrainWise/privacy.html`. No logo: it needs verification.
4. Google Auth Platform → Audience → **Publish app**. Until then only test users can sign in.

## Installing on the phone over Wi-Fi

1. Phone: Settings → Developer options → **Wireless debugging** on, same Wi-Fi as the computer.
2. Once: tap **Pair device with pairing code**, then run `adb pair <ip:port> <code>` with the values shown.
3. `powershell -ExecutionPolicy Bypass -File tool\deploy.ps1`

## Backup problems

Tap the cloud icon next to settings; it shows what is wrong and the technical text.

| Shown | What to do |
|---|---|
| Sign in again | normal on the web after a reload or an hour; on Android only when Google asks for it |
| The sheet was deleted or is in the trash | restore it in Drive, or tap **Create a new sheet** to back up everything on the device again |

## Sign-in problems

| Message | Cause |
|---|---|
| `ApiException: 10` on Android | the Android client is missing, or its package or SHA-1 is wrong |
| `origin_mismatch` on the web | the address isn't in the Web client's JavaScript origins |
| `access_denied` | the account isn't a test user and the app isn't published |
| 403 after signing in | an API isn't enabled, or the Drive permission wasn't ticked |
