# Redmine Simple Maintenance Plugin (redmine_simple_maintenance)

## 1. 概要 (Overview)

このプラグインは、Redmineにシンプルなメンテナンスモード機能を追加します。
外部プラグイン（Defaceなど）に依存せず、Redmineの標準機能であるフックと`before_action`のみを使用して実装されているため、クリーンで安定した動作を目指しています。

This plugin adds a simple maintenance mode feature to Redmine. It is implemented using only Redmine's standard Hooks and `before_action`, without dependency on external plugins like Deface, aiming for clean and stable operation.

## 2. 目的 (Purpose)

Redmine 6.x / Rails 7 のようなモダンな環境において、他のプラグインとの競合を避けつつ、以下の基本的なメンテナンス機能を提供することを目的とします。

* **アクセス制御:** メンテナンス中、管理者以外のユーザーのアクセスを専用ページに制限します。
* **事前通知:** メンテナンス中であることを、ログイン画面を含む全ページの上部にバナーで通知します。
* **管理者アクセス:** 管理者はメンテナンス中でもシステムにログインし、設定変更が可能です。
* **スケジュール機能:** 指定した期間だけ、自動でメンテナンスモードを有効にできます。

## 3. 使い方 (Usage)

1.  Redmineの **管理 > プラグイン** を開き、`Simple Maintenance Plugin`の「設定」をクリックします。
2.  以下の項目を設定し、「適用」をクリックします。

    * **メンテナンスモードを有効にする:** チェックを入れると、手動で即座にメンテナンスモードが開始されます。
    * **バナー用メッセージ:** ログイン画面や管理者ログイン中に表示される短いメッセージです。（3行以内推奨）
    * **メンテナンス画面用メッセージ:** 一般ユーザーがアクセスした際に表示される詳細なメッセージです。
    * **スケジュールを有効にする:** チェックを入れると、以下の指定日時に基づいて自動でメンテナンスモードが開始・終了します。
    * **開始日時 / 終了日時:** スケジュールメンテナンスの期間を指定します。(例: `2025-12-31 22:00`)

## 4. インストールとアンインストール (Installation / Uninstallation)

### インストール (Installation)

1.  このプラグインのディレクトリを、Redmineの`plugins`ディレクトリにコピーします。
    ```bash
    # 例
    cp -r redmine_simple_maintenance /path/to/redmine/plugins/
    ```
2.  Redmineを再起動します。
    ```bash
    # Redmineのルートディレクトリで実行
    touch tmp/restart.txt
    ```
3.  （本番環境の場合）アセットをプリコンパイルします。
    ```bash
    RAILS_ENV=production bundle exec rake assets:precompile
    ```

### アンインストール (Uninstallation)

1.  Redmineの`plugins`ディレクトリから、このプラグインのディレクトリを削除します。
    ```bash
    rm -rf /path/to/redmine/plugins/redmine_simple_maintenance
    ```
2.  Redmineを再起動します。
    ```bash
    touch tmp/restart.txt
    ```
