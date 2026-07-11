# Redmine Simple Maintenance Plugin

外部依存（Deface等）なしで動作する、シンプルなメンテナンスモードプラグインです。

## 機能

- **アクセス制御**: メンテナンス中、管理者以外のユーザーを専用ページに制限
- **バナー通知**: ログイン画面を含む全ページにメンテナンスバナーを表示
- **スケジュール機能**: 指定した期間に自動でメンテナンスモードを有効化/無効化
- **ログイン制御**: メンテナンス中にログイン可能なユーザーを設定で指定可能
- **SSO/OAuth保護**: 外部認証ボタン（SAML、OAuth、LDAP等）をメンテナンス中に無効化
- **多言語対応**: 英語、日本語、韓国語、中国語、ドイツ語をサポート

## 動作要件

- Redmine 6.x 以降

## インストール

1. プラグインディレクトリをRedmineの`plugins`ディレクトリにコピー:
   
   ```bash
   cd /path/to/redmine/plugins
   git clone https://github.com/seraph3000/redmine_simple_maintenance.git
   # または手動でコピー
   ```
2. Redmineを再起動:
   
   ```bash
   systemctl restart httpd
   ```
3. （本番環境）アセットをプリコンパイル:
   
   ```bash
   # サブディレクトリ運用の場合
   RAILS_RELATIVE_URL_ROOT=/redmine RAILS_ENV=production bundle exec rake assets:clobber
   RAILS_RELATIVE_URL_ROOT=/redmine RAILS_ENV=production bundle exec rake assets:precompile
   
   # サブディレクトリなしの場合
   RAILS_ENV=production bundle exec rake assets:clobber
   RAILS_ENV=production bundle exec rake assets:precompile
   
   # Apache以外のユーザーで実行した場合
   chown -R apache:apache ./public/assets
   ```

## 設定

**管理 > プラグイン > Simple Maintenance Plugin > 設定** から設定画面を開きます。

### 基本設定

| 設定項目                       | 説明                                                            |
| -------------------------------- | ----------------------------------------------------------------- |
| メンテナンスモードを有効にする | 即座にメンテナンスモードを開始                                  |
| バナー用メッセージ             | 全ページ上部に表示される短いメッセージ（Textile対応）           |
| メンテナンス画面用メッセージ   | ブロックされたユーザーに表示される詳細メッセージ（Textile対応） |

### スケジュール設定

| 設定項目                 | 説明                             |
| -------------------------- | ---------------------------------- |
| スケジュールを有効にする | 時間指定でのメンテナンスを有効化 |
| 開始日時                 | メンテナンス開始時刻             |
| 終了日時                 | メンテナンス終了時刻             |

### ログイン制御

| 設定項目                               | 説明                                                   |
| ---------------------------------------- | -------------------------------------------------------- |
| メンテナンス中にログイン可能なユーザー | カンマ区切りでユーザー名を指定（例:`admin, operator`） |

> **注意**: この項目が空の場合、ロックアウト防止のため `admin` がデフォルトで許可されます。

## 動作の仕組み

### メンテナンス中

- **一般ユーザー（ログイン中）**: 全画面でメンテナンス画面を表示、セッションは維持
- **一般ユーザー（ログイン試行）**: 許可リストにない場合は認証直後にサーバー側で安全にブロック
- **管理者**: バナーのみ表示、システムへのフルアクセス可能
- **外部認証ボタン**: CSSで視覚的に無効化

### メンテナンス終了後

- ユーザーはページをリロードするだけで通常操作に復帰
- 強制ログアウトなし、セッションは維持

## 対応認証プラグイン

> **注意**: 動作確認済みは `redmine_saml` のみです。他のプラグインは一般的なCSSクラス命名規則に基づいて実装しており、環境によっては期待通りに動作しない可能性があります。ご利用の環境で確認の上、必要に応じてセレクタを調整してください。

以下の外部認証ボタンがメンテナンス中に自動で無効化されます:

- redmine_saml (`#saml-login`)
- redmine_omniauth_google (`.google-login`)
- redmine_omniauth_azure (`.azure-login`)
- redmine_omniauth_github (`.github-login`)
- redmine_openid_connect (`.oidc-login`)
- redmine_cas (`.cas-login`)
- 汎用セレクタ (`.sso-login`, `.oauth-login`, `.external-login`, `[class*="omniauth-"]`)

カスタムセレクタを追加する場合は `assets/stylesheets/redmine_simple_maintenance.css` を編集してください。

## アンインストール

1. データベースからプラグイン設定を削除:
   
   ```bash
   cd /path/to/redmine
   RAILS_ENV=production bundle exec rails runner "Setting.find_by(name: 'plugin_redmine_simple_maintenance')&.destroy"
   ```
2. プラグインディレクトリを削除:
   
   ```bash
   rm -rf /path/to/redmine/plugins/redmine_simple_maintenance
   ```
3. Redmineを再起動:
   
   ```bash
   systemctl restart httpd
   ```

# 変更履歴

## [0.1.3] - 2026-07-11

### 変更

* 管理メニューアイコンをSVGスプライト（`sprite_icon`）へ移行

## [0.1.2] - 2026-04-01

### セキュリティ向上 (Security)

* **ユーザー名列挙（Username Enumeration）の防止** : フロントエンドでのログインボタン制御を廃止しました。UIの挙動から有効なユーザー名を推測される脆弱性を防ぐため、アクセス制御はすべてバックエンドで厳格に行われるように設計を変更しました。

### 変更 (Changed)

* ログインロジックのリファクタリング: 標準のログインボタンは全ユーザーに対して常に活性化されますが、権限のないユーザーは認証直後に安全にブロック（503メンテナンスページへリダイレクト）されます。
* 複雑なDOM監視処理（JavaScript）を削除し、コードベースをシンプル化しました。

## [0.1.1] - 2026-03-21

### 追加

- ドイツ語翻訳（@teatower に感謝）
- flatpickr日時ピッカーのロケール準備（fr, es, it, pt, ru）※将来の翻訳PR向け

### 変更

- flatpickrのロケール判定ロジックを改善

## [0.1.0] - 2025-03-13

### 追加

- 初回リリース
- 手動メンテナンスモード切替
- 開始/終了日時指定によるスケジュールメンテナンス
- 全ページにメンテナンスバナー表示
- 一般ユーザー向け全画面メンテナンス画面
- ログイン制御：メンテナンス中に許可するユーザー名を設定可能
- 外部認証ボタンの保護（SAML、OAuth、LDAP、CAS等）
- 多言語対応：英語、日本語、韓国語、中国語
- Flatpickr日時ピッカーのローカライズ対応

## ライセンス

MIT License - [LICENSE](LICENSE) ファイルを参照。

## 作者

seraph3000

