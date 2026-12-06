### 改写 Git 提交者

`rename.sh` 用 `git filter-branch` 改写**当前仓库本地分支**上的作者和提交者。提交哈希会变。远程不会自动更新。

#### 使用前

在目标仓库里先看清要改的身份：

```bash
git shortlog -sne --all
git log --all --format='%cn <%ce>' | sort | uniq -c
```

然后编辑 `rename.sh` 顶部的四项：

| 变量 | 作用 |
|---|---|
| `OLD_NAME` | 旧名字。留空则不按名字匹配 |
| `OLD_EMAIL` | 旧邮箱。留空则不按邮箱匹配 |
| `NEW_NAME` | 新名字，必填 |
| `NEW_EMAIL` | 新邮箱，必填 |

`OLD_NAME` 和 `OLD_EMAIL` 至少填一项。两项都填时，必须同时命中才改写。只填邮箱时，同名不同邮箱的提交不会被改到。作者和提交者分别判断，命中的那一侧会被改成新身份。

#### 运行

在要改写的仓库根目录执行：

```bash
/path/to/scripts/shell/tools/git/rename.sh
```

脚本改的是执行时所在的仓库，范围是本地分支（`git filter-branch -- --branches`），不含远程跟踪分支和 stash。

改完后确认：

```bash
git log --branches --format='%an <%ae> | %cn <%ce>' | sort | uniq -c
```

旧提交保存在 `refs/original/`。确认无误后可以删掉这些备份引用。

#### 推送到远程

本地历史和远程已经分叉，普通 `git push` 会被拒绝。每个要更新的分支都需要强制推送，例如 `main` 和 `dev` 都改过时，两个都要推。只推其中一个，另一个远程分支上仍是旧的提交者。
