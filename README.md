# IDFA Vault

自分の端末の IDFA（広告識別子）を、生体認証のうしろで確認・コピーするアプリです。
同じ Apple ID の他の端末の IDFA も、iCloud の非公開データベース（CloudKit）で同期してまとめて確認できます。
自分の IDFA を取れるのは iPhone・iPad だけです。macOS と visionOS はアプリに IDFA を渡さないので、Mac と Apple Vision Pro では、同じ iCloud の iPhone・iPad の IDFA を確認・コピーします。
広告・外部 SDK・サーバーはありません。

- 対応: iPhone・iPad・Mac・Apple Vision Pro（SwiftUI のマルチプラットフォームの 1 ターゲット）
- 言語: 英語（プライマリ）ほか主要言語
- [shilokuma-inc/template-app-ios](https://github.com/shilokuma-inc/template-app-ios) から作成しました。以下の「テンプレートの使い方」以降は、テンプレートの手順をこのアプリに合わせたものです

## Environment

- Xcode 26.6
- iOS / iPadOS 17.0 以上・macOS 14.0 以上・visionOS 1.0 以上
- Swift 6（Swift 6 言語モード / Strict Concurrency）
- SwiftUI / Swift Testing / XCTest（UI テスト）
- SwiftLint 0.65.1（Build Tool Plugin。バイナリだけを配布する [SwiftLintPlugins](https://github.com/SimplyDanny/SwiftLintPlugins) 経由）

## Status

<div style="margin:0px;padding:0px;">
  <table width="98%" style="border-collapse: collapse;border:2px double #000080;text-align:center;margin:auto;">
    <tbody>
      <tr>
        <td style="border:2px double #000080;">branch \ workflow</td>
        <td style="border:2px double #000080;">Build</td>
        <td style="border:2px double #000080;">Upload</td>
      </tr>
      <tr>
        <td style="border:2px double #000080;text-align:left;">main</td>
        <td style="border:2px double #000080;text-align:center;">
          <a href="https://github.com/shilokuma-inc/idfa-vault-ios/actions/workflows/build.yml?query=branch%3Amain">
            <img src="https://github.com/shilokuma-inc/idfa-vault-ios/actions/workflows/build.yml/badge.svg?branch=main" alt="Build">
          </a>
        </td>
        <td style="border:2px double #000080;text-align:center;">
        </td>
      </tr>
      <tr>
        <td style="border:2px double #000080;text-align:left;">develop</td>
        <td style="border:2px double #000080;text-align:center;">
          <a href="https://github.com/shilokuma-inc/idfa-vault-ios/actions/workflows/build.yml?query=branch%3Adevelop">
            <img src="https://github.com/shilokuma-inc/idfa-vault-ios/actions/workflows/build.yml/badge.svg?branch=develop" alt="Build">
          </a>
        </td>
        <td style="border:2px double #000080;text-align:center;">
          <a href="https://github.com/shilokuma-inc/idfa-vault-ios/actions/workflows/upload.yml?query=branch%3Adevelop">
            <img src="https://github.com/shilokuma-inc/idfa-vault-ios/actions/workflows/upload.yml/badge.svg?branch=develop" alt="Upload">
          </a>
        </td>
      </tr>
    </tbody>
  </table>
</div>

## テンプレートの使い方

### 1〜2. リポジトリの作成とプロジェクト名の変更（済み）

このリポジトリは template-app-ios の「Use this template」から作成し、`scripts/rename.sh IDFAVault` でプロジェクト名を `IDFAVault` に変更済みです（Discussions も有効化済み）。
`scripts/rename.sh` はテンプレートの名前（`IOSTemplateApp`）を置き換えるためのもので、このリポジトリでもう一度流すものではありません（テンプレートとの差分を小さく保つため、ファイルは残しています）。

### 3. 署名情報を設定する

署名情報やバージョンは pbxproj ではなく [Configs/Project.xcconfig](Configs/Project.xcconfig) に集約しています。
リポジトリ作成後、まず以下を書き換えてください。

| 設定 | 内容 |
|---|---|
| `DEVELOPMENT_TEAM` | Apple Developer Program の Team ID |
| `APP_BUNDLE_IDENTIFIER` | アプリ本体の Bundle Identifier。テストターゲットは `.Tests` / `.UITests` を付けて自動で派生します |
| `MARKETING_VERSION` | アプリのバージョン。ビルド番号（`CURRENT_PROJECT_VERSION`）は Upload が App Store Connect の全ビルドを見て決めるため、手で上げる必要はありません（「ブランチ運用と CI」）。`CURRENT_PROJECT_VERSION` は Upload のビルド番号の下限になります |
| `IPHONEOS_DEPLOYMENT_TARGET` / `MACOSX_DEPLOYMENT_TARGET` / `XROS_DEPLOYMENT_TARGET` | 最低サポート OS（iOS・iPadOS / macOS / visionOS） |

### 4. GitHub Secrets を設定する

Archive / Upload ワークフローは App Store Connect API Key で認証します。
リポジトリの Settings → Secrets and variables → Actions に以下を登録してください。

| Secret | 内容 |
|---|---|
| `EXPORT_OPTIONS` | `ExportOptions.plist` の内容。[docs/ExportOptions.sample.plist](docs/ExportOptions.sample.plist) の `teamID` を書き換えて、ファイルの中身をそのまま登録します |
| `APPLE_API_KEY_BASE64` | App Store Connect の API Key（`AuthKey_XXXXXXXXXX.p8`）を `base64 -i AuthKey_XXXXXXXXXX.p8` でエンコードした文字列 |
| `APPLE_API_KEY_ID` | API Key の Key ID |
| `APPLE_API_ISSUER_ID` | API Key の Issuer ID |

API Key は App Store Connect の「ユーザとアクセス → 統合 → App Store Connect API」で、App Manager 以上の権限で発行します。
App Store の掲載情報の反映で使う、審査の連絡先の Secrets（任意）は「8. App Store の掲載情報」を参照してください。
TestFlight の内部テスターの Secret（任意）は「5. App Store Connect にアプリを作成する」の「TestFlight の内部テスター」を参照してください。

### 5. App Store Connect にアプリを作成する

Bundle ID（App ID）は、Archive / Upload の最初のジョブ（`bundle-id`）が API Key で登録し、entitlements が求める iCloud（CloudKit）の capability も有効にします（[.github/scripts/ensure-bundle-id.rb](.github/scripts/ensure-bundle-id.rb)。2 回目以降は確認だけ）。登録すると「新規アプリ」のバンドル ID の候補に出るので、アプリを作る前に Archive か Upload を一度流します（Actions → Archive → Run workflow）。
証明書・プロビジョニングプロファイルは、Export のときに API Key で自動的に作成されます（`-allowProvisioningUpdates`）。
App Store Connect でのアプリ作成だけは API で行えないため、Web 画面で行います。

アプリを作らずに `develop` へ push しても問題ありません。Upload ワークフローがアップロードの前にアプリの有無を確認し（[.github/scripts/check-app-store-app.rb](.github/scripts/check-app-store-app.rb)）、アプリが無ければ「新規アプリ」画面に入力する値（名前・バンドル ID・SKU など）を Job Summary に表示して止まります。表示された値でアプリを作成してから、ワークフローを再実行してください。

SKU は Bundle ID と同じ値にします。SKU はユーザーには見えない社内用の ID で、後から変更できないため、迷わないようにルールを固定しています。

このアプリは iOS・macOS・visionOS の 3 つのプラットフォームに出すので、「新規アプリ」ではプラットフォームを 3 つともチェックします（後から足すときは、アプリのサイドバーのプラットフォームの横の「＋」）。
macOS・visionOS のアップロードは、App Store Connect のアプリにそのプラットフォームがあるときだけ行い、無ければ手順を Job Summary に出して飛ばします（[.github/scripts/check-app-store-platform.rb](.github/scripts/check-app-store-platform.rb)。iOS のアップロードは止めません）。

#### iCloud（CloudKit）

同じ Apple ID の端末の IDFA は、CloudKit のコンテナ `iCloud.jp.shilokuma.IDFAVault` の非公開データベースで同期します（[IDFAVault/IDFAVault.entitlements](IDFAVault/IDFAVault.entitlements)）。
App ID の登録と iCloud（CloudKit）の有効化は CI が API で行います（上の `bundle-id` ジョブ）。コンテナの作成と App ID への割り当て、スキーマの本番環境への反映は API Key では行えないので、Apple Developer と CloudKit Console で行います。

1. Apple Developer の Certificates, Identifiers & Profiles → Identifiers → iCloud Containers で `iCloud.jp.shilokuma.IDFAVault` を作る
2. `bundle-id` ジョブが App ID `jp.shilokuma.IDFAVault` を登録した後に、App ID を開いて iCloud の「Edit」で上のコンテナを割り当てる（iCloud を有効にした回の Job Summary にも手順が出ます）
3. CloudKit Console の Development 環境に、レコードタイプ `DeviceIDFA` とフィールド（`deviceID`・`deviceName`・`platform`・`idfa`・`attStatus` は String、`updatedAt` は Date/Time）を作り、Deploy Schema Changes で Production に反映する。TestFlight と App Store の版は Production を使う

- レコードは非公開データベースの専用のゾーン `Devices` に、端末ごとに 1 つ（レコード名は端末の UUID）置きます（[IDFAVault/Sync/DeviceSyncService.swift](IDFAVault/Sync/DeviceSyncService.swift)）。読み込みはクエリではなくゾーンの変更の取得なので、インデックスは要りません。「すべて削除」はゾーンごと消します
- 他の端末の追加・更新は、前面でロックを解除しているあいだ 20 秒ごとに読み直して反映します（push の通知は使っていません）

- 署名せずに作った archive には entitlement が入らないため、`_archive.yml` が archive の後に [Tools/embed_archive_entitlements.py](Tools/embed_archive_entitlements.py) でアドホック署名して iCloud の entitlement を埋め込み、Export した IPA・pkg に残ったかを確かめます。App ID にコンテナが割り当てられていないと、この確認で止まります
- macOS は iCloud の entitlement を profile の無いアドホック署名で付けると起動できないため、CI のテストと archive のアドホック署名（`IDFAVAULT_ADHOC_SIGNING=YES`）では付けません（[Configs/Project.xcconfig](Configs/Project.xcconfig)）

#### TestFlight の内部テスター

Upload ワークフローは、アップロードの前に TestFlight の内部テストグループ「Internal Testers」を作り、Secret `TESTFLIGHT_INTERNAL_TESTERS` のメールアドレスを内部テスターに追加します（[.github/scripts/ensure-internal-testers.rb](.github/scripts/ensure-internal-testers.rb)）。グループは「すべてのビルドへのアクセス」を有効にして作るため、以降のビルドは処理が終わりしだい自動で配信されます。2 回目以降の Upload では確認だけで何もしません。

| Secret | 内容 |
|---|---|
| `TESTFLIGHT_INTERNAL_TESTERS` | 内部テスターにするメールアドレス。複数のときはカンマ区切り。Organization かリポジトリの Secret に登録します。Organization の Secret に登録しておくと、テンプレートから作ったリポジトリすべてで使われます（private のリポジトリは下の注意を参照）。空なら何もしません |

- メールアドレスは変数（Variables）ではなく Secret に入れてください。変数の値は、ステップの `env:` の表示で Actions のログにそのまま出ます（public のリポジトリのログは誰でも見られます）。Secret の値は `***` で出ます
- Free プランの Organization の Secret は、private のリポジトリからは使えません。private のリポジトリでは、リポジトリの Secret に登録してください
- Upload のログ・注釈・Job Summary では、メールアドレスを伏せて「書いた順の何件目か（`t***@example.com`）」で示します。Secret は登録した後に値を見られないので、書いた順を控えておいてください
- 以前は変数 `TESTFLIGHT_INTERNAL_TESTERS` で渡していました。変数が残っていて Secret が無いと、Upload は変数の値を読まずに内部テスターの設定を省き、Secret に移すよう警告を出します。Secret に移したら、ほかのリポジトリが変数を使っていないかを確かめてから変数を消してください
- 内部テスターになれるのは App Store Connect のユーザー（「ユーザとアクセス」に登録されているメンバー）だけです
- テスターの追加に失敗してもアップロードは止めません。失敗した人は何件目かで Job Summary に表示され、原因を追う手がかり（テスターの記録・入っているグループとアプリ・App Store Connect のユーザーか・承諾されていない招待）もあわせて出ます
- グループの作成とテスターの追加には、API Key が App Manager 以上の権限である必要があります

### 6. ブランチ運用と CI

| ブランチ | Build（ビルド + テスト + SwiftLint） | Upload（Archive → Export → App Store Connect） |
|---|:-:|:-:|
| `main` | ✅ | |
| `develop` | ✅ | ✅ |
| `release/**` | ✅ | ✅ |
| その他の作業ブランチ | ✅（Unit テストのみ） | |
| Pull Request の作成時（opened / reopened / ready_for_review） | ✅ | |
| Fork からの Pull Request | ✅ | |

- Build は 1 つのジョブで iOS・macOS・visionOS を順にビルドします。UI テストを流すときは iOS Simulator でテストし、macOS と visionOS Simulator はビルドだけ確かめます。作業ブランチでは iOS もビルドだけにし、Unit テストを macOS で流します（Simulator の起動を待たないため）
- Archive / Upload は iOS → macOS → visionOS の順に 1 つずつ流します（macOS ランナーの同時実行枠を 1 つしか使わないため）。iOS・visionOS は IPA、macOS は pkg を Export します。前のプラットフォームが失敗しても次は流します
- `main` への push では Build だけを実行します。`main` には `develop` / `release/**` で Upload（Archive を含む）を通したものがマージされるためです
- Archive（Export まで。アップロードはしない）は手動実行だけです。Actions タブの Run workflow から、確かめたいブランチを選んで実行します
- Upload はブランチをまたいで 1 本ずつ流します。`develop` と `release/**` に続けてマージしても、後の Upload は先の Upload が終わってから始まります。ビルド番号は App Store Connect の最新ビルドを見て決めるため、並べて流すと同じ番号を選び、片方のアップロードが失敗します
- Upload のビルド番号は、最初のジョブ（`build-number`）が App Store Connect の全ビルド（iOS・macOS・visionOS の全バージョン）のいちばん大きい番号に 1 を足して決め、3 つのプラットフォームの archive に同じ番号を使います（[.github/scripts/next-build-number.rb](.github/scripts/next-build-number.rb)。決めた番号は Job Summary に出ます）。macOS はバージョンをまたいでも前のビルドより大きくないとアップロードできないため、バージョンを上げても止まらないようにしています。番号を手で飛ばしたいときは `Configs/Project.xcconfig` の `CURRENT_PROJECT_VERSION` を上げます（その値より小さくはしません）
- 順番を待っている Upload（状態は pending）は取り消さず、待ち始めた順に流します。同じブランチに続けて push したときも、push ごとに上げます（待てるのは 100 本まで）
- Upload も手動で実行できます。作業ブランチを TestFlight で確認したいときは、Upload を手動実行してそのブランチを選びます
- リポジトリ変数（Settings → Secrets and variables → Actions → Variables）に `ENABLE_DELIVERY=false` を設定すると Upload をスキップします（Archive は App Store Connect にアプリが無くても通るため止めません）。テンプレートリポジトリ自身はこの設定でアップロードを止めています。テンプレートから作成したリポジトリには引き継がれないため、何もしなければ従来どおり実行されます
- macOS・visionOS だけを止めたいときは、リポジトリ変数 `ENABLE_MACOS_DELIVERY=false` / `ENABLE_VISIONOS_DELIVERY=false` を設定します（Archive・Upload の両方で飛ばします）
- ドキュメントだけの変更（`**/*.md`、`docs/**`）では Build を実行しません。Upload（`develop` / `release/**` への push）は、ドキュメントだけの変更でも実行します
- 作業ブランチへの push では、時間のかかる UI テスト（`<プロジェクト名>UITests`）を省いて Unit テストだけ実行します。UI テストは Pull Request の作成時と `main` / `develop` / `release/**` への push で実行します。Fork からの Pull Request は push で実行されないため、更新（synchronize）を含むすべてのイベントで UI テストまで実行します
- Xcode のバージョンは [.github/workflows/_build.yml](.github/workflows/_build.yml) と [.github/workflows/_archive.yml](.github/workflows/_archive.yml) の `xcode-version` で固定しています。Environment の更新時はあわせて変更してください

### 7. PR 本文のスクリーンショット

UI の見た目が変わる変更では、Before / After のスクリーンショットを PR 本文に添付します。

- 画像は GitHub の添付ファイルとしてアップロードします。git の履歴やブランチには含まれず、マージ後も表示され続けます
  - ブラウザで PR を作る場合は、本文の入力欄に画像をドラッグ & ドロップします
  - CLI（エージェントを含む）では `gh` の `--attach`（gh v2.99.0 以上）を使います。本文に Markdown の表と `![Before](./before.png)` の形でローカルのパスを書き、同じファイルを `--attach` で渡すと、gh がその場でアップロード先の URL に書き換えます
  - HTML の `<img src="./before.png">` や `<table>` の中のパスは書き換わりません。表は Markdown で書き、幅をそろえたいときは作成後に `<img width="300">` へ置き換えます（下の例）
- アップロードした画像は削除できません。個人情報やトークンなどが写っていないか確認してから添付してください
- Before / After は表で横に並べ、同一条件（同じ端末・OS・外観モード・データ状態）で撮影します
- 影響する画面が複数ある場合は画面ごとに用意します。新規画面で Before が無い場合は「なし」と書きます

```bash
# body.md の表に ![Before](./before.png) と ![After](./after.png) を書いておく
gh pr create --title "..." --body-file body.md --assignee @me \
  --attach ./before.png --attach ./after.png

# 本文の画像を幅 300 の <img> に置き換える（本文を取得できたときだけ更新する）
body=$(gh pr view <番号> --json body -q .body) &&
  printf '%s\n' "$body" \
  | perl -pe 's{!\[([^\]]*)\]\((https://github\.com/user-attachments/assets/[^)\s]+)\)}{<img src="$2" alt="$1" width="300">}g' \
  | gh pr edit <番号> --body-file -
```

### 8. App Store の掲載情報（スクリーンショット・説明文・App 情報・ヘッダー）

App Store のプロダクトページに載せるものは、`AppStore/` の JSON を元ネタにして、手動実行のワークフローで App Store Connect に反映します。
反映先は「編集できる状態のバージョン」だけで、審査中・配信済みのバージョンには触りません。
`Metadata/App Store` の dry-run は、編集できるバージョンが無ければ審査中・配信中のバージョンと App 情報の値と比べるので（書き込みはしません）、審査中や配信後も JSON とのずれを確かめられます。

App Store Connect の「App 情報」のページにあるもの（名前・サブタイトル・プライバシーポリシーの URL・カテゴリ・コンテンツの権利・年齢制限）は全プラットフォームで共通です。
そのため、**どれか 1 つのプラットフォームの版が審査待ちのあいだは、App 情報が `WAITING_FOR_REVIEW` になって編集できません**。リジェクトされた別のプラットフォームの版の掲載文や審査メモを直すときも同じです。

- そのときの `Metadata/App Store` は止まらずに、App 情報だけを書き込まずに差分を出し、編集できる版の説明文・著作権・審査の情報・リリースの方法は書き込みます。dry-run でも「書き込まない」と出ます
- App 情報に差分があって書き込めなかったときは、ログの最後と実行の画面に警告（warning）を出します。審査待ちの版の審査が終わってから（配信されたら次のバージョンを作ってから）か、その版を審査から取り下げてから流し直します
- 審査待ちの版のプラットフォームは、入力 `platforms` から外します（入れると、その版で「編集できる状態のバージョンがありません」で止まり、後ろのプラットフォームと審査の情報まで流れません）
- カテゴリ・コンテンツの権利・年齢制限は iOS の回だけで比べて書き込むので、`platforms` から `IOS` を外すと比べず、差分があっても警告は出ません。iOS の版が審査待ちのあいだも、`IOS` を入れた dry-run なら比べられます。iOS の版が編集できるようになったら、`IOS` を入れて流し直して反映します
どのワークフローも、リポジトリ変数 `ENABLE_DELIVERY=false` のリポジトリ（テンプレート自身など）では反映しません。

| ワークフロー | 反映するもの | 元ネタ | ランナー |
|---|---|---|---|
| `Screenshots/App Store` | スクリーンショット（iPhone 6.3 inch / iPhone Duo / iPhone 6.9 inch / iPad 13 inch × 各言語） | `AppStore/screenshots.json` / `AppStore/languages.json` / `AppStore/app.json` | 撮影だけ macOS、縮小と反映は ubuntu |
| `Metadata/App Store` | 名前・サブタイトル・説明文・キーワード・プロモーションテキスト・最新情報・URL・プライバシーポリシーの URL・著作権、カテゴリ・コンテンツの権利・年齢制限・App Review に関する情報・リリースの方法と段階的リリース・価格と配信状況（既定は dry-run） | `AppStore/metadata/*.json` / `AppStore/app_info.json` | ubuntu |
| `Creative assets/App Store` | プロダクトページのヘッダーと検索結果のクリエイティブアセット（既定は dry-run） | `AppStore/creative_assets.json` / `AppStore/creative/<言語>/` | ubuntu |
| `Verify/App Store metadata` | PR で、文字数の上限・App 情報の書き方・撮影設定・撮影モードの Scene との対応を検査する | `AppStore/**` | ubuntu |

**スクリーンショット**

- 撮影はアプリの撮影モード（[IDFAVault/Screenshot/ScreenshotDemo.swift](IDFAVault/Screenshot/ScreenshotDemo.swift)）で行います。`Tools/capture_screenshots.sh` が `-screenshot-demo -screenshot-scene <名前>` と言語を起動引数で渡し、アプリはデモデータで目的の画面を開きます
- 画面を足すときは、`ScreenshotDemo.Scene` に case を足し、`IDFAVault.swift` の `rootView` で開く画面を返し、`AppStore/screenshots.json` の `scenes` に同じ名前を足します（1 表示サイズにつき 10 枚まで）
- App Store Connect で必須なのは iPhone 6.1 / 6.3 inch（`APP_IPHONE_61`、1206x2622 か 1179x2556）と iPhone Duo（`APP_IPHONE_DUO`）です。iPad に対応するアプリは iPad 13 inch も必須です。大型ディスプレイ（6.5 / 6.7 / 6.9 inch、`APP_IPHONE_67`）は任意ですが、6.3 inch の元になるので必ず撮ります（反映だけ外すなら `display_types` に `APP_IPHONE_61,APP_IPHONE_DUO` のように必要なものだけ書きます）
- 撮るのはリリースのときだけです。`release/**` ブランチを選んで手動実行します（それ以外のブランチでは止まります）
- macOS ランナーの枠を開発のビルドと取り合わないよう、撮影は 1 本ずつ流します。6.3 inch（`deriveFrom`）は撮らずに 6.9 inch を ubuntu で縮めて作り、App Store Connect への反映も ubuntu で行います
- iPhone Duo は Xcode 27.1 と iOS 27.1 のランタイムが要るので、`xcode-27` のランナーで撮ります（`screenshots.json` の `runsOn` / `xcodeVersion`）
- Simulator のランタイムは、機種ごとに「その機種に対応したもののうち、ビルドする SDK 以下で一番新しいもの」を選びます（iOS 27.1 のランタイムは iPhone Duo にしか対応しないので、Xcode 27.1 でもほかの機種は iOS 27.0 などで撮ります）
- 手元で撮るなら `Tools/capture_screenshots.sh APP_IPHONE_67 ja`（出力は `build/screenshots/`）
- Mac（`APP_DESKTOP`、2880x1800）と visionOS（`APP_APPLE_VISION_PRO`、3840x2160）は、このワークフローでは撮れません。手元で撮影モードで撮った英語の画像を `AppStore/screenshots/<表示サイズ>/en/` に置きます。ほかの言語では、プライマリ言語（英語）の画像が使われます
  - Mac: Release でビルドしたアプリを `-screenshot-demo -screenshot-scene <名前> -AppleLanguages "(en)"` で起動し、ウインドウを `screencapture -o -l <ウインドウ番号>` で撮ります。撮れる大きさは 2360x1480 なので、アプリの背景色の上に中央寄せで置き、2880x1800 にします
  - visionOS: Simulator で同じ起動引数を付けて開き、`xcrun simctl io <UDID> screenshot` で撮ります（3840x2160）。ウインドウが小さく写るので、中央を 1.5 倍に寄せます
  - 反映は `release/**` で撮るときに一緒に行います。撮らずに置いた画像だけを反映するときは、入力 `committed_only` をオンにします（どのブランチでも動きます）
- 反映だけが失敗したとき（Apple 側の取り込みが 20 分で終わらないなど）は、撮り直さずに、入力 `from_run` にその実行の ID を入れて流し直します。その実行の artifact を反映し、同じ画像が載っている言語は上げ直さずに取り込みの完了を待ちます（どのブランチからでも動きます。撮影元は `release/**` の実行に限ります）
- 流し直しても同じ画像の取り込みが何時間も終わらないときは、Apple 側で止まっています。入力 `reupload_pending` をオンにすると、取り込みが終わっていない画像を含むセットを消して上げ直します（`Creative assets/App Store` にも同じ入力があり、処理中のまま止まった画像を消して上げ直します）

**名前・説明文・最新情報**

- `AppStore/metadata/<言語>.json` と `shared.json` に書きます。テンプレートの仮の文言（`TODO:`）が残っているあいだは反映できません
- iOS・macOS・visionOS の版に、同じ説明文・キーワード・プロモーションテキスト・URL・著作権と審査の情報を書き込みます（入力 `platforms`、既定は `IOS,MAC_OS,VISION_OS`）。App Store Connect のアプリに無いプラットフォームは飛ばします。名前・サブタイトル・カテゴリ・年齢制限・価格・配信状況はアプリで共通なので、iOS の回だけ書き込みます
- 「このバージョンの最新情報」は `whatsNew` に `{"version": "1.1.0", "text": "…"}` の形で書きます。`version` が反映先のバージョンと一致するときだけ書き込むので、リリースごとに両方を書き換えます（最初のバージョンには最新情報の欄がありません）
- 名前（`name`）・サブタイトル（`subtitle`）も言語ごとの JSON に書きます（どちらも 30 字まで）。App Store Connect では「App 情報」の項目で、説明文とは別の場所（`appInfoLocalizations`）に書き込みます。アプリを作ったときの言語（日本語）以外は、App Store Connect に App 情報の言語が無いので、`missing_locales` を `create` にして追加します。追加するには `name` が要ります
- `shared.json` の `privacyPolicyUrl`（プライバシーポリシーの URL。すべてのアプリで必須）は全言語に、`copyright`（著作権。既定は `© 2026 Takumi Muraishi`）はバージョンに書き込みます。shilokuma のアプリのプライバシーポリシーは [shilokuma-inc/shilokuma-web](https://github.com/shilokuma-inc/shilokuma-web) の `privacy/apps.json` にアプリを足して `https://shilokuma.jp/privacy/<slug>/` に置きます

**App 情報・審査の情報・リリースの方法・価格と配信状況**

- `AppStore/app_info.json` に書き、`Metadata/App Store` が説明文の後に続けて反映します（`Tools/upload_app_info.py`）

| 項目 | JSON のキー | 書き込み方 |
|---|---|---|
| カテゴリ | `primaryCategory`（必須）・`secondaryCategory`・`primarySubcategories` / `secondarySubcategories` | カテゴリの ID（`UTILITIES` など）で書きます。ID が違えば、使える一覧を出して書き込む前に止まります。カテゴリを変えたときは、書いていない古いサブカテゴリを App Store Connect からも外します |
| コンテンツの権利 | `contentRightsDeclaration` | 第三者のコンテンツを使わないなら `DOES_NOT_USE_THIRD_PARTY_CONTENT` |
| 年齢制限 | `ageRating` | 質問ごとの回答。テンプレートはすべて「なし」（4+）なので、広告（`advertising`）・ほかの人の投稿（`userGeneratedContent`）などをアプリに合わせて見直します。`Tools/upload_app_info.py` の一覧にある質問が JSON に無いと PR の検査で落ちます。Apple が足した質問は検査では分からないので、審査に出す前に App Store Connect で未回答の質問が無いかを見ます |
| App Review に関する情報 | `review`（`demoAccountRequired`・`notesFile` か `notes`・`platformNotesFiles`） | メモは `notesFile` に書いたファイル（既定は [AppStore/review_notes.txt](AppStore/review_notes.txt)）の英文を書き込みます。macOS・visionOS の版は、`platformNotesFiles` にファイルがあればそちらを書き込みます。差分のログには、メモの内容を出さず字数だけを出します（App Store Connect にある今のメモに秘密が入っていても、public リポジトリのログに残らないようにするため）。連絡先とデモアカウントは JSON に書かず、下の Secrets から渡します。値はログに出しません |
| リリースの方法 | `release`（`releaseType`・`phasedRelease`。任意） | 省略すると App Store Connect の値を残します（テンプレートでは省略。既存のアプリに取り込んだときに、手動のリリースが自動に変わらないようにするため）。書くと、バージョンごとに、`MANUAL`（承認後に手動でリリース）か `AFTER_APPROVAL`（承認されたら自動でリリース）と、段階的リリース（7 日かけて自動アップデートの対象を広げる）を使うかを書き込みます。日時を指定するリリースと、始まった段階的リリースは扱いません（App Store Connect の画面で操作します） |
| 価格 | `pricing` | **App Store Connect で未設定のときだけ**無料にします。設定済みなら触りません |
| 配信状況 | `availability` | **App Store Connect で未設定のときだけ**、すべての国と地域（`"ALL"`）か指定した国と地域で配信します。設定済みなら触りません |

- 価格と配信状況は、最初のリリースの前に一度だけ決める項目です。JSON を書き換えても配信中のアプリの価格や配信先が変わらないよう、設定済みなら書き込みません。変えるときは App Store Connect の「価格および配信状況」で行います
- App Review に関する情報の連絡先は、次の Secrets から渡します。Organization の Secrets に登録しておくと、テンプレートから作ったリポジトリすべてで使われます。登録していなければ連絡先は書き込まず、Job Summary の「審査に出す前に App Store Connect で入力が要るもの」に出ます

| Secret | 内容 |
|---|---|
| `APP_REVIEW_CONTACT_FIRST_NAME` / `APP_REVIEW_CONTACT_LAST_NAME` | 審査の連絡先の名・姓 |
| `APP_REVIEW_CONTACT_PHONE` | 審査の連絡先の電話番号（`+81 90 1234 5678` のように国番号から） |
| `APP_REVIEW_CONTACT_EMAIL` | 審査の連絡先のメールアドレス |
| `APP_REVIEW_DEMO_ACCOUNT_NAME` / `APP_REVIEW_DEMO_ACCOUNT_PASSWORD` | デモアカウント（`review.demoAccountRequired` が `true` のアプリだけ。リポジトリの Secrets に登録します） |

**審査メモと画面収録**

新しいアプリの最初の審査では、Guideline 2.1 - Information Needed で次の 6 つを求められることが多く、出していないと審査が 1 往復止まります（2026-10 に numer0n-lens-ios で実際に返されました）。
提出の時点で App Review に関する情報の「メモ」と「添付ファイル」に入れておきます。

1. 実機（最新の OS）で撮った画面収録。アプリの起動から始め、典型的な使い方を見せる。アカウントの登録・ログイン・削除、ユーザーの投稿（通報とブロック）、課金があれば、その流れも映す
2. アプリの目的・対象ユーザー・解決する課題と価値
3. 主な機能の使い方（ログイン情報やサンプルファイルが要るならそれも）
4. 使っている外部サービス（データ提供元・認証・決済・AI など）
5. 地域による機能や内容の違い（無いならそう書く）
6. 規制のある業種か、第三者の保護された素材（商標・著作物など）を含むか。含むなら使ってよいことを示す資料

- 2〜6 は [AppStore/review_notes.txt](AppStore/review_notes.txt) の雛形の `TODO:` を英語で書き換え、`Metadata/App Store` でメモに反映します。UI が英語でなければ、ボタンの文言を原文のまま引用し、角括弧で英訳を添えると、審査の担当者が画面と突き合わせられます
- 1 の画面収録は API で反映しないので、App Store Connect の「App Review に関する情報」の添付ファイルに付けます。撮る前に、審査に出すビルドを TestFlight で実機に入れ、一度削除してから入れ直して初回起動の状態にします。集中モードで通知を止め、ホーム画面からアプリを起動するところから撮ります
- 画面収録は**プラットフォームの版ごと**に、その OS の実機で撮って添付します。visionOS の版は、iPhone の動画だけを添付していたので、Vision Pro の実機の動画を求められて戻ってきました（2026-11-11）。macOS・visionOS の版のメモは [AppStore/review_notes_macos.txt](AppStore/review_notes_macos.txt)・[AppStore/review_notes_visionos.txt](AppStore/review_notes_visionos.txt) に分けています（`app_info.json` の `review.platformNotesFiles`）。画面の説明や手順を変えたら、3 つのメモをそろえて直します
- このアプリは画面収録中に IDFA を隠すので（「Hide During Screen Recording or Mirroring」、既定はオン）、撮る前にアプリの設定でオフにします。動画には本物の IDFA が写るので、URL で公開せず、添付ファイルで渡します
- アプリ名や説明文に他社の商標（番組名・ゲーム名など）を入れるなら、6 で聞かれます。許諾が無ければ Guideline 5.2.1（知的財産）で名前を変えるよう求められることがあるので、名前を決める段階で判断します

**プロダクトページのヘッダーと検索結果**（[App Store asset best practices](https://developer.apple.com/app-store/asset-best-practices/)）

- iOS 27 / iPadOS 27 以降の App Store では、スクリーンショットとは別に、プロダクトページのヘッダー（21:9、3840x1646）と検索結果（3:2、3840x2560）に画像を載せられます
- 元は [AppStore/creative/src/creative.html](AppStore/creative/src/creative.html)。色と文言（`TODO:`）をアプリに合わせて書き換え、6.9 inch のスクリーンショットを撮ってから `Tools/render_creative_assets.sh build/screenshots/APP_IPHONE_67` で書き出し（Google Chrome を使います）、画像もコミットします
- ヘッダーは初めて来た人にアプリのいちばんの価値を 1 つだけ、検索結果は何をするアプリかを実際の画面と一緒に伝えます。端末によって左右が切れるので、大事なものは中央に寄せます。他社のロゴ・価格・URL・受賞歴は入れません
- `Creative assets/App Store` を `ref-data` → `dry-run` → `upload` の順に流して反映します。置き場所のグループと画像の仕様は、App Asset Library の参照データから引きます
- 反映したら、App Store Connect のプレビューで iPhone / iPad の見え方を確かめてから審査に出します

**審査に出す前に App Store Connect で手入力するもの**

API が無い・アカウントで一度だけ行うなど、ワークフローで反映できないものです。

| 項目 | 理由・手順 |
|---|---|
| アプリの作成（名前・プライマリ言語・バンドル ID・SKU） | API で作れません。「5. App Store Connect にアプリを作成する」の手順で、Upload の Job Summary に出る値で作ります |
| App Review に関する情報の添付ファイル（実機の画面収録） | API で反映していません。最初の審査では求められることが多いので、上の「審査メモと画面収録」の手順で撮って添付します |
| App のプライバシー（収集するデータの申告） | API がありません。[IDFAVault/PrivacyInfo.xcprivacy](IDFAVault/PrivacyInfo.xcprivacy) とプライバシーポリシーに合わせて「App のプライバシー」で答え、公開します |
| 2 つ目以降のバージョンの作成 | 今は App Store Connect の画面で作る運用にしています（「iOS アプリ」の＋）。作らずに `Metadata/App Store` を流すと「編集できる状態のバージョンがありません」で止まります（dry-run は配信中の値と比べます） |
| ビルドの選択と審査への提出 | リリースの判断なので人が行います。輸出コンプライアンスは [IDFAVault/Info.plist](IDFAVault/Info.plist)（iOS は [IDFAVault/Info-iOS.plist](IDFAVault/Info-iOS.plist)）の `ITSAppUsesNonExemptEncryption`（`false`）で申告済みなので、聞かれません |
| デジタルサービス法（EU）の取引業者の情報 | アプリごとではなくアカウントで一度だけ行います（「ビジネス」）。登録済みなら不要です |
| App プレビュー（動画。任意） | ワークフローでは反映していません。載せるときは App Store Connect のメディアマネージャで追加します |

流す順は、（2 つ目以降のバージョンでは App Store Connect でバージョンを作ってから）`Metadata/App Store` を dry-run で実行して Job Summary の差分を確かめ → `dry_run` を外して実行 → 最後に出る「審査に出す前に App Store Connect で入力が要るもの」を App Store Connect で埋める、です。

## アプリアイコン

アイコン（仕様書 7 章の案 B「ID / FA 2 段」）は [Tools/render_app_icon.swift](Tools/render_app_icon.swift) で描いています。デザインの原本の寸法とグラデーションをそのまま 1024px に引き伸ばしたものです。

```bash
swift Tools/render_app_icon.swift /tmp/idfa-icon
```

| 書き出すもの | 置き場所 |
| --- | --- |
| `icon-1024.png`（iOS。正方形・透明なし） | `IDFAVault/Assets.xcassets/AppIcon.appiconset/AppIcon.png` |
| `mac-<px>.png`（macOS。標準の角丸の枠） | `AppIcon.appiconset/mac-<px>.png`（16〜1024） |
| `vision-back.png` / `vision-front.png`（visionOS の奥と手前の層） | `AppIcon-Vision.solidimagestack` |

visionOS だけ別のアイコン（`AppIcon-Vision`）を使うよう、`ASSETCATALOG_COMPILER_APPICON_NAME[sdk=xros*]` で切り替えています。

## 構成

```
.
├── Configs/                 # xcconfig（署名情報・バージョン・Deployment Target）
├── IDFAVault/               # アプリ本体（SwiftUI。iOS・macOS・visionOS 共通）
├── IDFAVaultTests/          # Unit テスト（Swift Testing）
├── IDFAVaultUITests/        # UI テスト（XCTest）
├── IDFAVault.xcodeproj      # 共有スキーム IDFAVault を含む
├── AppStore/                # App Store の掲載情報（言語・撮る画面・説明文・クリエイティブアセット）
├── Tools/                   # スクリーンショットの撮影と App Store Connect への反映・archive への entitlements の埋め込み
├── docs/                    # ExportOptions.plist のサンプル
├── scripts/                 # rename.sh
├── .swiftlint.yml           # SwiftLint 設定
└── .github/
    ├── ISSUE_TEMPLATE/      # Issue テンプレート
    ├── pull_request_template.md
    ├── scripts/             # check-app-store-app.rb / check-app-store-platform.rb（App Store Connect のアプリ・プラットフォームの有無を確認）・next-build-number.rb（Upload のビルド番号を決める）
    └── workflows/
        ├── _build.yml       # 共通処理: ビルド + テスト + SwiftLint（iOS・macOS・visionOS。workflow_call）
        ├── _archive.yml     # 共通処理: Archive → Export（→ Upload）（1 回で 1 プラットフォーム。workflow_call）
        ├── build.yml        # 全ブランチの push / Fork からの PR
        ├── archive.yml      # Archive → Export の確認（手動実行）
        ├── upload.yml       # develop / release/** の push
        ├── app-store-*.yml  # App Store の掲載情報の反映（手動実行）
        └── verify-app-store-metadata.yml  # 掲載情報の検査（PR）
```

- プロジェクトはフォルダ同期グループ（Xcode 16 以降の形式）で管理しているため、ファイルの追加・削除で pbxproj は変わりません
- SwiftLint は Build Tool Plugin として全ターゲットに適用され、CI では `swiftlint lint --strict` としても実行されます。ルールは [.swiftlint.yml](.swiftlint.yml) で管理します
- CI のワークフローは `*.xcodeproj` の名前と同名の共有スキームが存在することを前提にしています
- [IDFAVault/PrivacyInfo.xcprivacy](IDFAVault/PrivacyInfo.xcprivacy) はプライバシーマニフェストです。UserDefaults（`@AppStorage`）の利用だけを申告しています。データの収集・トラッキング・ほかの理由の申告が必要な API を足したら、ここと App Store Connect の「App のプライバシー」を更新してください

## License

© 2026 Takumi Muraishi. All rights reserved. 詳しくは [LICENSE](LICENSE) を見てください。

- リポジトリは CI のために public にしていますが、オープンソースではありません。ソースコード・絵・App Store の掲載情報の複製、改変、再配布、ストアへの提出は、書面での許可がない限りできません（GitHub の利用規約が認める閲覧と fork は除きます）
- このアプリの名前、アイコン、キャラクターを、ほかのアプリに使うこともできません
- フォントや音、Swift package など第三者の素材は、それぞれのライセンスのままです
- 2026 年 12 月 3 日にこの表示を入れる前の版は MIT License でした。その許諾は当時の版には引き続き及びますが、この表示を入れた後に加えた内容・変えた内容には及びません
