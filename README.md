# NAME
git-cc - TUI tool to create git commits following the Conventional
Commits specification

# VERSION
Version 1.0.18

# SYNOPSIS

This tool helps to write git commits that conform to the [Conventional Commits](https://www.conventionalcommits.org) standard.

Running this program will bring up a tui that will assist you in insuring all
of your commits conform to the CC standard.

You will be asked to select from a list of commit types, add an optional scope,
be prompted for a commit description. You will also be asked if this commit is
a breaking change, if so you will be prompted for a breaking change
description. Before the commit is submitted you will be given an opportunity to
edit the commit message.

# EXAMPLE

`$ git cc README.md`

This will bring up the following screen:

```
Git Conventional Commit:



Choose the commit type:(↑↓ + ↵  or # to select, d for descriptions)

 0. feat
 1. fix
 2. refactor
 3. perf
 4. test
 5. docs
 6. style
 7. build
 8. ops
 9. revert
10. chore
```

You can use the arrows to move up and down the type list. Return (↵ ) will
accept the selected choice.  You can also make a choice by typing the number
corresponding to your desired type.  Typing a 'd' will bring up descriptions
for each of the types.

After selecting a type, you will be asked for the scope:  

```
Git Conventional Commit:

docs:

Scope:(optional, ↵  to skip)?
```

Scopes are optional. Return (↵ ) will skip it.  

```
Git Conventional Commit:

docs(readme):

Scope:(optional, ↵  to skip)? readme
Commit Description:?
```

Next you provide the commit description.

Then you are asked if this is a Breaking Change. If it is then you can provide
the Breaking Change Description.  

```
Git Conventional Commit:

docs(readme): Add Readme.md

Scope:(optional, ↵  to skip)? readme
Commit Description:? Add Readme.md
Breaking change [y/N]? y
Breaking Change Description:?
```

Finally, you are given the opportunity to edit the commit message.  

```
Git Conventional Commit:

docs(readme): Add Readme.md

Scope:(optional, ↵  to skip)? readme
Commit Description:? Add Readme.md
Breaking change [y/N]?
Edit Body of commit [y/N]?
```

Then the commit is submitted.

# INSTALLATION

See INSTALL.md

# HISTORY
This module was originally developed under the name `MERM::Base`.


# LICENSE AND COPYRIGHT

This software is Copyright © 2024-2026 by Matt Martini.

This is free software, licensed under:

  The GNU General Public License, Version 3, June 2007
