# Git

```bash
git st                          # status
git lg                          # log gráfico (alias do .gitconfig)
git co -b feature/nome          # nova branch
git push -u origin HEAD         # push branch atual

git add -p                      # stage interativo
git restore --staged .          # unstage tudo
git restore arquivo             # descartar alterações

git fetch --prune               # limpar refs remotas
git pull                        # pull
git rebase origin/main          # rebase na main

git stash push -m "msg"         # guardar alterações
git stash pop                   # recuperar

git commit --amend              # alterar último commit
git reset --soft HEAD~1         # desfazer commit (mantém changes)
```
