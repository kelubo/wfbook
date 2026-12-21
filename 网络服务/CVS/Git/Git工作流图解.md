# Git 五个区域与命令流向图解

本文用一张图梳理 Git 的数据在五个区域之间的流转关系，以及常用命令的方向。命令关系准确，可作为 `Git.md` 的图解补充。

![Git 工作流程图](Images/Git工作流程图.jpg)

*图：Git 工作区、暂存区、本地仓库、远程跟踪分支、远程仓库及命令流向（原图保留于 `Images/`）。*

## 五个区域

| 区域 | 位置 | 作用 |
| --- | --- | --- |
| Working Directory 工作区 | 本地 | 你正在修改的文件（未暂存） |
| Staging Area 暂存区 | 本地 | 临时存放改动，准备提交 |
| Local Repository 本地仓库 | 本地 | 保存提交历史（本地分支） |
| Remote-Tracking Branch 远程跟踪分支 | 本地 | 记录远程分支状态（如 origin/main） |
| Remote Repository 远程仓库 | 远程服务器 | 托管在 GitHub / GitLab 等 |

前三个区（工作区、暂存区、本地仓库）都在**你的电脑上**，远程跟踪分支也在本地，只是记录远端状态；只有远程仓库在远程服务器上。这是 Git"分布式"的关键：大部分操作无需联网。

## 命令流向

| 命令 | 方向 | 说明 |
| --- | --- | --- |
| `git add` | 工作区 → 暂存区 | 把改动加入暂存（stage selected changes） |
| `git commit` | 暂存区 → 本地仓库 | 生成一次本地提交（create a local commit） |
| `git push` | 本地仓库 → 远程仓库 | 上传本地提交（upload local commits） |
| `git fetch` | 远程仓库 → 远程跟踪分支 | 只下载，不合并（download only, no merge） |
| `git merge` | 远程跟踪分支 → 工作区 | 把已获取的更新合并到当前分支（merge fetched changes） |
| `git pull` | 远程仓库 → 工作区 | = `fetch + merge`（或 rebase），更新本地分支 |
| `git reset` | 暂存区 → 工作区 | 取消暂存（默认），改动仍留在工作区 |
| `git stash` | 工作区 → 储藏区 | 临时保存未提交改动 |
| `git stash apply` | 储藏区 → 工作区 | 恢复但保留 stash |
| `git stash pop` | 储藏区 → 工作区 | 恢复并删除 stash |

## 易混淆区别

1. **add ≠ commit**：`add` 只是暂存，`commit` 才会形成提交。
2. **fetch ≠ pull**：`fetch` 只拿远端更新，`pull` 会拿并整合（= fetch + merge/rebase）。
3. **apply ≠ pop**：`apply` 恢复后仍保留 stash，`pop` 恢复后会移除。
4. **工作区 ≠ 暂存区**：前者是你正在修改的文件，后者是准备提交的内容。

## 与库内其他文档的关系

- `Git.md`：Git 概述、分支模型、性能基准等。
- `git_dir.md`：`.git` 目录结构与 commit / 对象 / HEAD 的内部机制。
- 本文：五个区域与命令流向的图解速查，不重复上述内容。

> 资料来源：公开 Git 工作流图解（2026-09-21 截图），原图保留于 `Images/Git工作流程图.jpg`。命令关系已核对，与 Git 官方模型一致。核查日期：2026-12-21。
