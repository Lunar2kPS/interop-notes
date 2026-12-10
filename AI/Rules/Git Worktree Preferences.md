# Git Worktree Preferences
In general, when I ask (or you decide) to use git worktrees, please use C:/dev-worktrees/$REPO_NAME/$BRANCH_NAME, where $BRANCH_NAME has invalid path characters replaced with dashes. These worktrees allow us to work in parallel more easily. By default, please commit and push the changes to the branch I specify for the repo and any changed submodule(s).

Commits in the main repo that purely update a git submodule pointer after the changes should have a commit message such as "Updated git submodule for `com.gm.vaas.vehicle-downloads`", or whatever the name of the submodule is.
