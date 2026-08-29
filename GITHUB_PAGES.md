# GitHub Pages 公開手順

`build/` はGitHub Pagesへ配信する静的Web成果物です。GitHub Actionsがこのフォルダを自動公開します。

1. GitHubで新しい空のリポジトリを作成します。
2. このプロジェクト全体を、`main`ブランチへpushします。
3. GitHubの `Settings > Pages` を開きます。
4. `Build and deployment > Source` で `GitHub Actions` を選択します。
5. `Actions`タブで `Deploy GitHub Pages` が成功するまで待ちます。
6. Actionsのデプロイ結果に表示されるURLを開くとプレイできます。

PowerShellでpushする例:

```powershell
Set-Location "G:\Codex\PC_file_sorting"
git init
git add .
git commit -m "Initial PC file sorting game"
git branch -M main
git remote add origin https://github.com/<ユーザー名>/<リポジトリ名>.git
git push -u origin main
```

すでにGit管理済みの場合は、`git init`を実行せず、変更をcommitしてpushしてください。

更新後は次のコマンドで再ビルドします。

```powershell
& "G:\Codex\_shared\Godot\4.7.2\Godot_v4.7.2-stable_win64_console.exe" `
  --headless `
  --path "G:\Codex\PC_file_sorting" `
  --export-release "Web" "G:\Codex\PC_file_sorting\build\index.html"
```
