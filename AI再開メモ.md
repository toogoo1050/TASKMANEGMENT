# Claude Code セッション再開方法

## 一番手軽な方法：時計マークを押す

VSCode の Claude Code パネルにある **時計マーク（履歴ボタン）** をクリック。
過去のセッション一覧が表示されるので、再開したいものを選ぶ。

---

## ターミナルから再開する方法

```bash
/resume
```

過去のセッション一覧が表示され、選択して再開できる。

---

## 会話ログの保存場所

```
~/.claude/projects/-Users-togomizuho-Desktop-hennshuu-Raisetech-taskmanegment/
```

`.jsonl` ファイルとして保存されている。Finder で確認したい場合：

1. Finder を開く
2. `Command + Shift + G`
3. `~/.claude/projects/` と入力して移動

---

## よくある焦りポイント

**「画面からメッセージが消えた！」**
→ 消えたわけではなく、長い会話を Claude が自動圧縮しているだけ。
　時計マークから該当セッションを再開すれば文脈は引き継がれる。

---

## 一番の予防策

こまめに **git commit** しておく。
会話ログが消えてもコードが残っていれば実害なし。

---

## 開発環境の起動手順（毎回必要）

### 1. Docker Desktop を起動

Mac の Launchpad から **Docker** を開く。
メニューバーに🐳が出て「Docker Desktop is running」になるまで待つ。

### 2. PostgreSQL を起動

Cursor でこのプロジェクト（taskmanegment）を開いた状態でターミナルを新規で開くと、自動でプロジェクトのフォルダにいる。あとは `cd backend` だけで OK。

```bash
cd backend
docker compose up -d
```

今どこにいるか確認したいときは `pwd` を打つ。

### 3. Spring Boot（バックエンド）を起動

```bash
cd backend
./mvnw spring-boot:run
```

起動成功のサイン：

```
Started TaskManagementApplication in X.XXX seconds
```

### 4. 動作確認（任意）

```bash
curl http://localhost:8080/api/tasks
```

`[]` が返ってきたら OK。

---

## 開発環境の停止手順

Spring Boot：ターミナルで `Ctrl + C`

PostgreSQL：

```bash
cd ~/Desktop/hennshuu/Raisetech/taskmanegment/backend
docker compose stop
```

---

## 2026/12/16 進捗メモ（AWS × Terraform 環境構築）

### 完了したこと

- AWS CLI インストール（v2.44.1）
- AWS CLI 設定（`aws configure --profile raisetech`）
- Terraform インストール（v1.17.3）

### AWSアカウントについて

- 新型アカウント（AWS Builder ID でログイン）を使用
- IAMユーザーを作成し AdministratorAccess を付与
- アクセスキーを発行して AWS CLI に設定済み
- リージョンは `ap-northeast-1`（東京）に設定

### 次回やること

- 動画を見ながら Terraform のコードを作成
- `terraform/` ディレクトリを作り直してファイルを書く

### 参考記事

- 新型AWSアカウントについて: https://qiita.com/daji110728/items/a8424992cfa392bfa90c

---

## 2026/12/18 進捗メモ（EC2作成〜削除の一連の流れ）

### やったこと・わかったこと

#### AWSの基本概念

- **AWS** = Amazonが貸してくれるクラウドサーバー群。自分でサーバーを買わなくていい
- **EC2** = AWSの仮想サーバー。`t3.micro` は小さめサイズで無料枠あり（750時間/月）
- **VPC** = EC2を置く仮想ネットワーク。マンションの住所みたいなもの
- **Security Group** = ファイアウォール。SSH（22番）と API（8080番）だけ許可
- **SSH** = サーバーに遠隔操作で入る仕組み。鍵（.pem）が一致しないと入れない

#### Terraformの基本概念

- **IaC（Infrastructure as Code）** = インフラをコードで管理する考え方
- **Terraform** = IaCを実現するツール。コードに「こんなサーバー作って」と書いたら実行してくれる
- **terraform init** = 必要なプラグインをダウンロード（初回だけ）
- **terraform plan** = 何が作られるかプレビュー（実際には何も作らない）
- **terraform apply** = 実際にAWSにリソースを作成
- **terraform destroy** = 作ったリソースを全部削除

#### 今回のTerraformファイル構成

```
terraform/
  main.tf       ← AWS接続設定（リージョン・プロファイル）
  variables.tf  ← 変数定義（my_ip、キーペア名など）
  terraform.tfvars ← 変数の実際の値（Gitに上げない！）
  vpc.tf        ← VPC・サブネット・セキュリティグループ
  ec2.tf        ← EC2サーバー本体（AMI・インスタンスタイプ）
  outputs.tf    ← 作成後にIPやSSHコマンドを表示
  rds.tf        ← 後で追加予定（Step 2）
  s3.tf         ← 後で追加予定（Step 3）
  cloudfront.tf ← 後で追加予定（Step 3）
```

#### ハマったポイントと解決策

- **SCP（サービスコントロールポリシー）エラー** = 新型AWSアカウントは東京（ap-northeast-1）が使えない
→ シドニー（ap-southeast-2）に変更して解決
- **ec2:DescribeImages がブロックされる** = データソースでAMI自動取得できない
→ `aws ec2 describe-images` で手動取得して直接指定（`ami-0c479a4e701d21a0c`）
- **terraform.tfvars と .example の違い** = .example はテンプレート（Git管理）、tfvars は本物（Git管理外）

#### 課金について

- EC2は **起動している間ずっと課金される**（terraform apply した瞬間から）
- 無料枠（750時間/月）とクレジットがあるので実質$0になる可能性が高い
- 使わないときは必ず `terraform destroy` で削除する

#### 次にやること（段階的デプロイ）

- Step 1: EC2のみ ← **完了** ✅
- Step 2: EC2 + RDS ← **完了** ✅
- Step 3: EC2 + RDS + S3（フロントエンド追加）

#### 再開時のコマンド

```bash
cd terraform
terraform apply   # EC2を再作成
# 確認後
terraform destroy # 削除
```

---

## 2026/12/19 進捗メモ（EC2動作確認 + Nginx）

### やったこと

#### EC2の動作確認フル手順

```bash
# 1. EC2作成
cd terraform
terraform apply   # yes で実行 → IPアドレスが表示される

# 2. SSH接続
ssh -i ~/.ssh/raisetech-key.pem ec2-user@<EC2のIP>
# 初回は「yes」と入力

# 3. Java確認
java -version     # openjdk 21 が表示されればOK

# 4. Nginxインストール・起動
sudo dnf install -y nginx
sudo systemctl start nginx

# 5. ブラウザで確認
# http://<EC2のIP> にアクセス → 「Welcome to nginx!」が出ればOK

# 6. 終了・削除
exit              # EC2から抜ける
terraform destroy # AWSのリソースを全削除（課金ストップ）
```

#### Terraformの部分更新（セキュリティグループに80番ポートを追加）

- vpc.tf に80番ポートの ingress を追加
- `terraform apply` を実行 → `1 changed` と表示され、EC2を再作成せずにSGだけ更新された
- **ポイント：Terraformは差分だけ適用する。全部作り直すわけではない**

#### 今回学んだ概念

- **ポート** = サーバーへの入り口の種類（22:SSH、80:HTTP、8080:Spring Boot）
- **Nginx** = Webサーバーソフト。本番でも使う本物。今回は動作確認用として使った
- **terraform apply の差分更新** = コードを変えて apply すると変更点だけ反映される

#### ハマりポイント

- ブラウザのURLをターミナルに打ち込んでしまった（zsh: no such file or directory）
→ ブラウザのURL欄に入力するもの

---

## 2026/12/22 進捗メモ（RDS接続確認）

### やったこと

#### RDS追加の手順

1. `vpc.tf` にプライベートサブネット2つ（AZ分散）とRDS用SGを追加
2. `rds.tf` にRDSインスタンスを定義（PostgreSQL 16, db.t3.micro）
3. `variables.tf` に `db_password` を追加
4. `terraform.tfvars` に `db_password` を記入
5. `terraform apply` → 12リソース作成（RDSは5〜10分かかる）

#### EC2からRDSへの接続確認手順

```bash
# EC2内でPostgreSQLクライアントをインストール
sudo dnf install -y postgresql16

# RDSに接続（SSL必須）
psql "host=<RDSエンドポイント> dbname=taskmanagement user=postgres sslmode=require"
# パスワードを入力

# テーブル確認
\dt   # → "Did not find any relations"（Spring Boot未起動なので空で正常）

# 抜ける
\q
```

#### 今回の構成

```
インターネット
  ↓（アクセス不可）
RDS（プライベートサブネット）← EC2からのみ5432番ポート許可
  ↑
EC2（パブリックサブネット）← SSHで入って操作
```

#### ハマりポイント

- パスワードをターミナルに直接打ち込んでしまった（`Mypass〇〇〇〇: command not found`）  
→ `psql` コマンドを実行してから `Password:` プロンプトで入力する
- RDSはSSL接続が必要 → `sslmode=require` を付ける
- パスワードに `!` が入ると問題になることがある → シンプルな英数字推奨
- RDSの削除は時間がかかる（2〜3分）

#### Nginxとブラウザの関係

- **Nginx = サーバー側のソフト**（EC2の中で動く・返す側）
- **ブラウザ = クライアント側のソフト**（Macの中で動く・見る側）
- ブラウザは「見せて！」とお願いするだけで、自分からコンテンツを返す機能はない

```
Safari（Mac）  →  「見せて！」  →  Nginx（EC2）
               ←  「はい！」   ←
```

- ローカルで `http://localhost:5173`（Vite）や `http://localhost:8080`（Spring Boot）が
返答できるのも、裏でサーバーソフトが動いているから。ブラウザが返しているわけではない

| ソフト | 動く場所 | 役割 |
|------|------|------|
| ブラウザ（Safari・Chrome） | 自分のMac | リクエストする側 |
| Nginx | EC2（AWS） | Webページを返す側 |
| Spring Boot | EC2 or ローカル | APIを返す側 |
| Vite（開発サーバー） | ローカル | フロントエンドを返す側 |

#### 小学生向けまとめ

- **ブラウザ = 注文する人**（お客さん）
- **Nginx = 料理を持ってくる人**（店員さん）
- 注文する人だけでは料理は出てこない！必ず「返す側」のソフトが必要

```
あなた → Safari → 「見せて！」→ Nginx（EC2）
                  「はい！」  ←
```

---

## 2026/12/26 進捗メモ（フロント・バックEC2分離構成でのフルデプロイ完了）

### やったこと

#### EC2を2台構成に変更（教材に合わせた構成）

前回は EC2 1台に Nginx + Spring Boot を同居させていたが、教材の構成に合わせて分離した。

```
ブラウザ（自分のIPのみ）
  ↓ HTTP :80
EC2①（Nginx）← フロントエンド専用：React の静的ファイルを配信
  ↓ API :8080（ブラウザから直接）
EC2②（Spring Boot）← バックエンド専用：API サーバー
  ↓
RDS（PostgreSQL）
```

#### Terraform 変更内容

- `ec2.tf`：フロントエンド用 EC2（Nginx）を追加
- `vpc.tf`：セキュリティグループを2つに分割
  - `frontend_ec2_sg`：ポート 22・80（自分の IP のみ）
  - `backend_ec2_sg`：ポート 22・8080（自分の IP のみ）
  - `rds_sg`：バックエンド EC2 SG からの 5432 のみ
- `outputs.tf`：各 EC2 の IP・SSH コマンド・API URL を出力

#### デプロイ手順（2台構成）

```bash
# 1. インフラ構築（EC2×2 + RDS）
cd terraform && terraform apply
# → backend_ec2_public_ip と frontend_ec2_public_ip が出力される

# 2. バックエンドビルド → EC2② に転送・起動
cd backend && ./mvnw clean package -DskipTests
scp -i ~/.ssh/raisetech-key.pem target/taskmanagement-0.0.1-SNAPSHOT.jar \
  ec2-user@<バックエンドIP>:~/app.jar
ssh -i ~/.ssh/raisetech-key.pem ec2-user@<バックエンドIP>
sudo mv ~/app.jar /opt/app/app.jar
nohup java -jar /opt/app/app.jar \
  --spring.datasource.url=jdbc:postgresql://<RDSエンドポイント>:5432/taskmanagement \
  --spring.datasource.username=postgres \
  --spring.datasource.password=<パスワード> \
  > ~/app.log 2>&1 &
# 確認：curl http://localhost:8080/api/tasks → [] が返ればOK

# 3. フロントビルド → EC2① に転送・Nginx に配置
cd frontend
VITE_API_URL=http://<バックエンドIP>:8080 pnpm build
scp -i ~/.ssh/raisetech-key.pem -r dist/* ec2-user@<フロントエンドIP>:~/frontend-dist/
ssh -i ~/.ssh/raisetech-key.pem ec2-user@<フロントエンドIP>
sudo cp -r ~/frontend-dist/* /usr/share/nginx/html/

# 4. ブラウザで http://<フロントエンドIP> を開いて確認
# 5. 終了後は terraform destroy で課金ストップ
```

#### 追加されたドキュメント・スキル

- `docs/インフラ構成.md`：AWS構成図・ネットワーク設計・デプロイ手順
- `docs/技術スタック.md`：AWS・Terraform セクション追加
- `.claude/skills/quality-check/SKILL.md`：Terraform の品質チェック手順（fmt・validate）追加

### 次回やること

- 現時点でフルデプロイは完了。次のテーマ候補：
  - `application-production.yml` を使った本番設定ファイルの切り替え（教材の推奨方式）
  - HTTPS 対応（SSL 証明書 / ACM + ALB）
  - CI/CD パイプライン構築（GitHub Actions）
