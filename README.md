# タスク管理アプリ

個人のタスクをカンバンボードで管理するWebアプリです。  
「やること / やってる最中 / 完了」の3ステータスでタスクを管理できます。

---

## 機能

| 機能 | 説明 |
|------|------|
| タスク作成 | タスク名を入力して追加できる |
| カンバンボード表示 | 「やること」「やってる最中」「完了」の3列で表示 |
| ステータス移動 | リスト間でカードをドラッグ＆ドロップで移動できる |
| 並び替え | 同じリスト内でドラッグ＆ドロップで順序変更できる |
| タスク削除 | 確認モーダルを経て削除できる |
| タスク編集 | タイトル・ステータス・優先度・期限日・カテゴリ・メモを編集できる |
| 優先度表示 | 高・中・低の優先度をカードにバッジ表示 |
| 期限日表示 | 期限日をカードに表示、期限切れは赤字で強調 |
| スマホ対応 | 640px 以下でレスポンシブレイアウト（縦並び）に切り替わる |
| タッチ操作 | スマホからタッチ長押しでドラッグ＆ドロップできる |

---

## 技術スタック

### バックエンド

| 技術 | バージョン | 役割 |
|------|-----------|------|
| Java | 21 | プログラミング言語 |
| Spring Boot | 3.4.5 | WebフレームワークAPI作成） |
| Spring Data JPA | Spring Bootに同梱 | DB操作ライブラリ |
| Lombok | Spring Bootに同梱 | コード省略ライブラリ |

### フロントエンド

| 技術 | バージョン | 役割 |
|------|-----------|------|
| React | 19.3.1 | UIフレームワーク |
| TypeScript | 7.0.2 | 型安全な開発 |
| Vite | 8.3.6 | 開発サーバー・ビルドツール |
| dnd-kit | 6.3.1 | ドラッグ&ドロップ |
| Axios | 1.21.1 | バックエンドAPIとの通信 |

### データベース・インフラ

| 技術 | バージョン | 役割 |
|------|-----------|------|
| PostgreSQL | 16 | データ保存 |
| Docker | - | ローカル DB 環境の構築・管理 |

### AWS インフラ

| 技術 | 役割 |
|------|------|
| EC2①（t3.micro） | Nginx を動かすフロントエンド専用サーバー |
| EC2②（t3.micro） | Spring Boot を動かすバックエンド専用サーバー |
| RDS（db.t3.micro） | マネージド PostgreSQL |
| VPC / セキュリティグループ | ネットワーク分離・IP 制限 |
| Terraform | インフラをコードで管理（IaC） |

---

## ディレクトリ構成

```
taskmanegment/
├── backend/        # Spring Boot（Java）
│   └── src/
│       └── main/java/com/taskmanagement/
│           ├── controller/   # APIエンドポイント
│           ├── service/      # ビジネスロジック
│           ├── entity/       # DBテーブルのモデル
│           └── repository/   # DB操作
├── frontend/       # React + TypeScript
│   └── src/
├── terraform/      # Terraform（AWS インフラ定義）
│   ├── main.tf     # プロバイダー設定
│   ├── vpc.tf      # VPC・サブネット・セキュリティグループ
│   ├── ec2.tf      # EC2 インスタンス
│   ├── rds.tf      # RDS インスタンス
│   └── outputs.tf  # 出力値（EC2 IP など）
├── docs/           # 設計ドキュメント
└── 要件定義書.md
```

---

## 起動方法

### 前提条件

- Java 21
- Node.js / pnpm
- Docker

### 1. データベース起動

```bash
docker compose up -d
```

### 2. バックエンド起動

```bash
cd backend
./mvnw spring-boot:run
```

### 3. フロントエンド起動

```bash
cd frontend
pnpm install
pnpm dev
```

ブラウザで http://localhost:5173 を開く。

#### スマホ・他デバイスからアクセスする場合

```bash
pnpm dev --host
```

`--host` を付けると同一 LAN 内の他デバイスからもアクセスできる。  
`.env` の `VITE_API_URL` にバックエンドを起動しているマシンの LAN IP を設定する。

```
VITE_API_URL=http://<PCのIPアドレス>:8080
```

---

## AWS へのデプロイ

フロントエンドとバックエンドを別々の EC2 サーバーに分けて構成する。

```
ブラウザ
  ↓ HTTP :80
EC2①（Nginx）← React の静的ファイルを配信
  ↓ API :8080
EC2②（Spring Boot）← API サーバー
  ↓
RDS（PostgreSQL）
```

### デプロイ手順の概要

```bash
# 1. インフラ構築
cd terraform && terraform apply

# 2. バックエンドビルド → EC2② に転送・起動
cd backend && ./mvnw clean package -DskipTests
scp -i ~/.ssh/raisetech-key.pem target/taskmanagement-0.0.1-SNAPSHOT.jar \
  ec2-user@<バックエンドIP>:~/app.jar

# 3. フロントエンドビルド → EC2① に転送・Nginx に配置
cd frontend
VITE_API_URL=http://<バックエンドIP>:8080 pnpm build
scp -i ~/.ssh/raisetech-key.pem -r dist/* ec2-user@<フロントエンドIP>:~/frontend-dist/

# 4. 環境削除（課金ストップ）
cd terraform && terraform destroy
```

詳細は [インフラ構成](docs/インフラ構成.md) を参照。

---

## ドキュメント

| ドキュメント | 内容 |
|-------------|------|
| [要件定義書](要件定義書.md) | 背景・目的・非機能要件 |
| [機能一覧](docs/機能一覧.md) | 実装する機能の一覧 |
| [機能要件](docs/機能要件.md) | ユースケースと各機能の詳細要件 |
| [画面設計](docs/画面設計.md) | 画面一覧・操作フロー |
| [データベース設計](docs/データベース設計.md) | テーブル定義・ER図 |
| [技術スタック](docs/技術スタック.md) | 使用技術・バージョン一覧 |
| [インフラ構成](docs/インフラ構成.md) | AWS 構成・Terraform・デプロイ手順 |
| [開発フロー](docs/開発フロー.md) | イシュー → ブランチ → PR → マージの手順 |
