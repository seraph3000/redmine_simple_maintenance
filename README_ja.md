## README_ja.md（日本語）


# Redmine Simple Maintenance（redmine_simple_maintenance）

Redmine に **シンプルなメンテナンスモード**を追加するプラグインです。  
Deface などの外部依存は使わず、Redmine のフックとコントローラの `before_action` だけで動作します（なるべく衝突しにくい設計）。

## 主な機能

- **メンテナンス中のアクセス制御**
  - メンテナンス ON の間、**管理者以外**は専用メンテナンス画面を表示（HTTP **503**）。
- **バナー通知**
  - メンテナンス ON の間、全ページ（ログイン画面含む）上部にバナーを表示。
- **管理者は通常利用可能**
  - 管理者はメンテナンス中でもログインして設定変更できます。
  - このプラグインの設定画面は常に通すため、「自分で閉じ込めた」事故が起きにくいです。
- **スケジュールメンテナンス**
  - 手動 ON/OFF に加え、開始/終了日時を指定して自動で ON にできます。
- **Textile 対応メッセージ**
  - バナー／メンテ画面のメッセージは `textilizable` でレンダリングされ、設定画面には wiki ツールバーが付きます。
- **ログイン画面の軽い調整（任意）**
  - メンテナンス ON 時、`<body>` に `maintenance-active` を付与。
  - 同梱 CSS で `#login-form` を薄くし、`#saml-login`（存在する場合）を無効化します。

## 動作環境

- Redmine 6.x（Rails 7.2 / Ruby 3.2+ 推奨）

## インストール

1. プラグインを Redmine の `plugins/` 配下へ配置します。
   ```bash
   cp -r redmine_simple_maintenance /path/to/redmine/plugins/
   ```

2. Redmine を再起動します。

   * Passenger の例:
     ```bash
     touch /path/to/redmine/tmp/restart.txt
     ```

3. 本番環境ではアセットをプリコンパイルします。

   ```bash
   RAILS_ENV=production bundle exec rake assets:precompile
   ```

## 設定（使い方）

以下から設定できます。

* **管理 → プラグイン → Simple Maintenance → 設定**
* または **管理メニュー → Maintenance Mode**（このプラグインが追加します）

設定項目:

* **メンテナンスモードを有効にする**：手動で即 ON/OFF。
* **バナー用メッセージ（要約）**：ページ上部の短い告知。
* **メンテナンス画面用メッセージ（詳細）**：一般ユーザーに表示する本文。
* **スケジュールを有効にする + 開始/終了日時**：指定期間だけ自動で ON。

### 日時フォーマット

* `YYYY-MM-DD HH:MM`（例：`2026-01-31 22:00`）
* サーバ側判定は `Time.zone`（Redmine のタイムゾーン）を使います。

## 動作仕様（ざっくり）

* メンテナンス ON 判定は次のどちらか:

  * 手動 ON（`メンテナンスモードを有効にする`）、または
  * スケジュール有効かつ現在時刻が開始〜終了の範囲内
* ON の場合:

  * 管理者以外は `maintenance/index` を返し、HTTP ステータスは **503**。
  * `account#login` / `logout` / `lost_password` はブロックしません（管理者ログインのため）。
  * 画面上部のバナーは `view_layouts_base_body_top` フックで差し込みます。

## 多言語

`en` / `ja` / `ko` / `zh` のロケールを同梱しています。
（※設定画面のスケジュール項目の一部ラベルは現状日本語ベタ書きです）

## アンインストール

1. `plugins/` からディレクトリを削除:

   ```bash
   rm -rf /path/to/redmine/plugins/redmine_simple_maintenance
   ```

2. Redmine を再起動（必要なら再プリコンパイル）します。

## ライセンス

MIT License（MITライセンス）です。`LICENSE` を参照してください。

