# Simple IdP Rails

シンプルなSAML 2.0 Identity Provider（IdP）の実装です。Rails 8とsaml_idp gemを使用して構築されています。

## 概要

このアプリケーションは、SAML 2.0プロトコルを使用したSingle Sign-On（SSO）を提供するIdPです。
複数のService Provider（SP）を管理し、ユーザー認証を一元化できます。

## 主な機能

- ユーザー登録・認証
- SAML 2.0 IdPメタデータの提供
- SAML SSO（Single Sign-On）
- Service Provider（SP）の管理
- IdP情報の表示と証明書ダウンロード

## 技術スタック

- **Ruby**: 3.3.0
- **Rails**: 8.0.2
- **データベース**: SQLite3
- **認証**: bcrypt
- **SAML**: saml_idp gem
- **コンテナ**: Docker / Docker Compose

## 環境構築

### 前提条件

- Docker
- Docker Compose

### 起動手順

1. **リポジトリのクローン**
   ```bash
   git clone <repository-url>
   cd simple_idp_rails
   ```

2. **証明書の生成**

   SAML署名に必要な証明書と秘密鍵を生成します：
   ```bash
   # config/certsディレクトリを作成
   mkdir -p config/certs

   # 秘密鍵と証明書を生成（有効期限10年）
   openssl req -x509 -newkey rsa:2048 -keyout config/certs/idp_private_key.pem \
     -out config/certs/idp_certificate.pem -days 3650 -nodes \
     -subj "/C=JP/ST=Tokyo/L=Tokyo/O=SimpleIdP/OU=Development/CN=localhost"
   ```

   **注意**: これらのファイルは機密情報を含むため、`.gitignore`に追加されておりGit管理対象外です。

3. **Dockerコンテナのビルドと起動**
   ```bash
   docker compose up --build
   ```

4. **データベースのセットアップ**
   ```bash
   docker compose exec web rails db:create db:migrate
   ```

5. **アプリケーションにアクセス**

   ブラウザで以下のURLを開きます：
   ```
   http://localhost:13001
   ```

## 使い方

### 1. ユーザー登録

IdP側でユーザーを作成します。

1. ブラウザで `http://localhost:13001` にアクセス
2. 「新規登録」をクリック
3. メールアドレスとパスワードを入力して登録
4. 登録後、自動的にログインされます

### 2. IdP情報の確認

SP側の設定に必要なIdP情報を確認します。

1. ログイン後、ホーム画面で「IdP情報」をクリック
2. 以下の情報が表示されます：
   - **メタデータURL**: `http://localhost:13001/saml/metadata`
   - **ログインURL (SSO URL)**: `http://localhost:13001/saml/auth`
   - **証明書**: ダウンロードボタンから取得可能

### 3. SP側への設定

SP（Service Provider）アプリケーションの管理画面で、以下の情報を設定します：

- **IdPメタデータURL**: `http://localhost:13001/saml/metadata`

  または手動設定の場合：
  - **IdP Entity ID**: `http://localhost:13001/saml/metadata`
  - **SSO URL**: `http://localhost:13001/saml/auth`
  - **証明書**: IdP情報画面からダウンロードしたファイル

### 4. IdP側でのSP情報の登録

IdP側でSPの情報を登録します。

1. ホーム画面で「SP管理」をクリック
2. 「新規SP登録」をクリック
3. 以下の情報を入力：
   - **SP名**: 任意の識別名（例: "My Application"）
   - **イシュア（Entity ID）**: SPのEntity ID（例: `http://localhost:3000/users/sign_in`）
   - **ログインレシーバ（ACS URL）**: SPのACS URL（例: `http://localhost:3000/users/saml`）
   - **ログアウトURL（SLO URL）**: （オプション）SPのログアウトURL
   - **メタデータURL**: （オプション）SPのメタデータURL
4. 「作成」ボタンをクリック

### 5. SSOログインのテスト

1. SP側のアプリケーションで「SAMLでログイン」などのSSO開始ボタンをクリック
2. IdPのログイン画面が表示される（未ログインの場合）
3. IdPにログイン済みの場合は、自動的にSP側にリダイレクトされます
4. SP側でログインが完了し、ユーザー情報が表示されます

## 主要なエンドポイント

### 公開エンドポイント

- `GET /saml/metadata` - IdPメタデータ（XML）
- `GET /saml/auth` - SAML SSO エンドポイント（GET）
- `POST /saml/auth` - SAML SSO エンドポイント（POST）

### 認証が必要なエンドポイント

- `GET /` - ホーム画面
- `GET /idp_info` - IdP情報表示
- `GET /idp_info/certificate` - 証明書ダウンロード
- `GET /service_providers` - SP一覧
- `POST /service_providers` - SP作成
- `PATCH /service_providers/:id` - SP更新
- `DELETE /service_providers/:id` - SP削除

### ユーザー管理

- `GET /users/sign_up` - ユーザー登録画面
- `POST /users/sign_up` - ユーザー登録処理
- `GET /users/sign_in` - ログイン画面
- `POST /users/sign_in` - ログイン処理
- `DELETE /users/sign_out` - ログアウト

## ディレクトリ構造

```
.
├── app/
│   ├── controllers/
│   │   ├── saml_controller.rb          # SAML IdP機能
│   │   ├── service_providers_controller.rb  # SP管理
│   │   └── idp_info_controller.rb      # IdP情報表示
│   ├── models/
│   │   ├── user.rb                     # ユーザーモデル
│   │   └── service_provider.rb         # SPモデル
│   └── views/
│       ├── saml/
│       │   └── post_response.html.erb  # SAML POST binding
│       ├── service_providers/          # SP管理画面
│       └── idp_info/                   # IdP情報画面
├── config/
│   ├── initializers/
│   │   └── saml_idp.rb                 # SAML IdP設定
│   └── certs/
│       ├── idp_certificate.pem         # X.509証明書
│       └── idp_private_key.pem         # 秘密鍵
└── docker-compose.yml
```

## 証明書について

本プロジェクトでは、開発用の自己署名証明書が含まれています（`config/certs/`）。

**本番環境では必ず新しい証明書を生成してください。**

### 新しい証明書の生成方法

```bash
# config/certsディレクトリに移動
cd config/certs

# 秘密鍵と証明書を生成（有効期限10年）
openssl req -x509 -newkey rsa:2048 -keyout idp_private_key.pem \
  -out idp_certificate.pem -days 3650 -nodes \
  -subj "/C=JP/ST=Tokyo/L=Tokyo/O=SimpleIdP/OU=Development/CN=localhost"
```

## トラブルシューティング

### ポート13001が使用中の場合

`docker-compose.yml`の以下の行を変更してください：

```yaml
ports:
  - "13001:3001"  # 左側のポート番号を変更（例: "14001:3001"）
```

変更後、`config/initializers/saml_idp.rb`も更新してください：

```ruby
config.base_saml_location = "http://localhost:14001/saml/metadata"
config.organization_url = "http://localhost:14001"
```

### SP側でIssuerエラーが出る場合

SP側の設定で、IdP Entity IDが正確に一致しているか確認してください：
- IdP Entity ID: `http://localhost:13001/saml/metadata`

### データベースのリセット

```bash
docker compose exec web rails db:reset
```

## セキュリティに関する注意事項

このアプリケーションは開発・学習目的で作成されています。本番環境で使用する場合は、以下の対策を実施してください：

1. **証明書の再生成**: 本番用の正式な証明書を使用
2. **環境変数の管理**: 秘密鍵やデータベース情報を環境変数で管理
3. **HTTPS化**: 本番環境では必ずHTTPSを使用
4. **パスワードポリシー**: より厳格なパスワード要件を設定
5. **セッション管理**: セッションタイムアウトの適切な設定
6. **ログ監視**: 不正アクセスの検知

## ライセンス

MIT License

## 参考資料

- [SAML 2.0 Specification](https://docs.oasis-open.org/security/saml/v2.0/)
- [saml_idp gem](https://github.com/18F/saml_idp)
- [Ruby on Rails](https://rubyonrails.org/)
