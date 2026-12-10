# Security Policy for the git-cc distribution.

Report security issues by email to Matt Martini <matt.martini@imaginarywave.com>.

This is the Security Policy for git-cc.

The latest version of the Security Policy can be found in the
[git repository for git-cc](https://github.com/mattmartini/git-cc/blob/main/SECURITY.md).

# How to Report a Security Vulnerability

Security vulnerabilities can be reported to the current git-cc maintainers
by email to Matt Martini <matt.martini@imaginarywave.com>.

Please include as many details as possible, including code samples or test
cases, so that we can reproduce the issue.  Check that your report does
not expose any sensitive data, such as passwords, tokens, or personal
information.

Please *do not* use the public issue reporting system on GitHub issues for
reporting security vulnerabilities.

Please do not disclose the security vulnerability in public forums until
past any proposed date for public disclosure, or it has been made public
by the maintainers.  That includes patches or pull requests.

## Response to Reports

The maintainer(s) aim to acknowledge your security report as soon as
possible.  However, this project is maintained by a single person in their
spare time, and they cannot guarantee a rapid response.  

Please note that the initial response to your report will be an
acknowledgement, with a possible query for more information.  It will not
necessarily include any fixes for the issue.

The project maintainer(s) may forward this issue to the security contacts
for other projects where we believe it is relevant. This may include
embedded libraries, system libraries, prerequisite modules or downstream
software that uses this software.

# Which Software This Policy Applies To

Any security vulnerabilities in git-cc are covered by this policy.

Security vulnerabilities in versions of any libraries that are included in
git-cc are also covered by this policy.

Security vulnerabilities are considered anything that allows users to
execute unauthorised code, access unauthorised resources, or to have an
adverse impact on accessibility or performance of a system.

Security vulnerabilities in upstream software (prerequisite modules or
system libraries), are not covered by this policy unless they
affect git-cc, or git-cc can be used to exploit vulnerabilities in them.

Security vulnerabilities in downstream software (any software that
uses git-cc, or plugins to it that are not included with the
git-cc distribution) are not covered by this policy.

## Supported Versions of git-cc

The maintainer(s) will only commit to releasing security fixes for
the latest version of git-cc.

Note that the git-cc project only supports major versions of Bash released
in the past 7 years (Bash v5.0+), even though git-cc will run on older
versions of Bash.  If a security fix requires us to increase the minimum
version of Bash that is supported, then we may do so.

## Usage

Please see the software documentation for further information.
