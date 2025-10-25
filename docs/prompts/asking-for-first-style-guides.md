
I would like to spend a little time cleaning up the bash scripts in 'bin' of this project.

They were all vibe coded with no real coding guidelines in place.  And i would like to standardize some things about the bash scripts before I let the project grow too large.

Before we proceed with that though, it is vital that you gain context on the project as a whole.  So that aspects of the starting guidelines I am providing to you below will make sense.  Much of the guide lines I describe will require this context.

I think I would like to tackle this by creating a small series of code guide line docs.

In the 'docs' folder off the project root I would like to create 3 documents: 'code-guidelines.md', 'code-guidelines-bash.md', and 'code-guidelines-nix.md'.

The 'code-guide.md' should contain some general guidelines to follow no matter the code being written.

The 'code-guide-bash.md' document should contain guidelines focused on bash.

The 'code-guide-nix.md' document should contain guidelines focused on nix.

The 'code-guide-alejandra-nix.md' does not need to be created or modified.  It contains the style guides the alejandra nix linting tool is based upon.  This is the nix linting tool I plan to implement into our workflow. It should be specifically referenced by 'code-guide-nix.md'.

The 'code-guidelines.md' should contain a small section on bash, telling the reader to refer to the 'code-guidelines-bash.md' file for details on code guidelines relating to bash.

The 'code-guidelines.md' should contain a small section on nix, telling the reader to refer to the 'code-guidelines-nix.md' file for details on code guidelines relating to bash.

The 'code-guide-nix.md' should contain a section on the alejandra nix coding style, which we lint against.  And refer the reader to the document 'code-guide'alejandra-nix.md' for reference.

I would like to give you some basic guidelines below to get started.  But this is not a complete list.

I simply wish to give you a bit to start with.  Then we can get the files created, and evolve them together for a bit.

Relating to bash scripts:
- All bash scripts should pass 'shellcheck'.  The bash script linting tool should be ran against all bash scripts, and all warnings and errors should be dealt with.  In the rare instance where the suggestion given by shellcheck should happen to be irrelevant or something we shouldn't listen to, we should disable the shellcheck warning with the appropriate shellcheck comment in the code before the error or warning occurs.
- All scripts should be built using functions for every task or step that the script is expected to take.  Then the script should have a 'main' loop, which calls all the functions in the correct order, in order to execute the script.  It is ok if the main loop is used for script logic, but it should not perform any actual tasks.
- All functions and variables should follow a naming convention that uses Kebab case.  (E.g. my-variable-name).  However, functions which are local to a script should be prefixed with a single hyphen.  Same thing with variables.  Variables that are specific to that script should also be prefixed with a single hyphen (E.g. _script-based-variable).  And variables which are localized to a specific function should be prefixed with two hyphens (E.g. __local-variable).  All variables should be in lowercase unless they are environment variables. Functions should be in all lowercase.
- Every script should be heavily commented.  Each script should have at the very top of it an in depth description of what the purpose and point of the script is. What workflow is it intended to be a part of?  Does it solve any problems?  What problems does it solve?
- Functions and variables should also be commented. Particular attention should be paid towards commenting code that represents something out of the ordinary.  For example if we are trying to fetch the output of a command, but that command provides its output to standard error instead of standard out, we will have to catch that output differently than we would if it was output to standard out.  So we would not be able to use a standard grep or awk for instance on that output.  We would have to do something special.  That something special, and the decision behind it should be heavily commented before it occurs in the code to explain why we are doing something out of the ordinary.
- Every bash script should support the command line options -h and --help, used to display a help page for the script.  Even if the script is simple and doesn't take command line options.  This help page should summarize the purpose of the script, in a similar way that the script has comments at the top of it detailing its purpose.  But the help page description should be geared towards users.  While the description of the script in the comments at the top of the script should be geared for developers.
- Scripts that may be destructive in nature in any way should always ask for confirmation.  But should also always provide a non-interactive option of -y and --yes to automatically accept all confirmations.  All confirmations should be thusly worded in the positive: E.g.: "This could be destructive.  Are you sure you want to continue?"
- All scripts should be able to be ran fine from any location.  It should not be required to run the script from the same directory the script is in, or to have to run it from the project root using 'bin/script-name'.  All scripts should run exactly the same way, no matter what folder the script is being called from the user's terminal. In some of our scripts we handle this using a block of code at the top of the script that defines some script variables we can refer to later in the script logic, if we need to in order to ensure the script works correctly from all locations.  The example below does not use the desired naming conventions, as the script has not had my desired naming conventions applied to it yet.  However, it is a real example of something in one of the scripts currently:

<script path check>
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
</script path check>

- Rather than using standard 'echo' to display messages to the console or user, I want to use a custom function named '_uwu' for this purpose.  This function should be able to be supplied with a number that dictates what kind of message it should provide.  Such as Error/Warnings, Info, and Debug. It should also be able to be provided with a verbosity level that would dictate how verbose the script should be.  This verbosity level should be able to be provided to the script using -v [num] or --verbose [num]. Scripts should default to an informative verbosity that shows what steps the script is taking and what is being done, as well as providing error and warning messages.  But they should also include a debug level of verbosity which echos a statement about what is being done for almost every step in the script.  An example of what this looks like can be seen below:

<example debug function>
#!/bin/bash

# Default verbosity level (0 = silent, 1 = errors/warnings, 2 = info, 3 = debug)
DEBUG_VERBOSITY=0

# Function to set the global verbosity level
set_debug_verbosity() {
  DEBUG_VERBOSITY=$1
}

# Custom debugging echo function
debug_echo() {
  local level=$1
  shift # Remove the first argument (level)
  local message="$@"

  if [[ $DEBUG_VERBOSITY -ge $level ]]; then
    case $level in
      0) # Silent (should not be used for messages, but for setting the level)
        ;;
      1) # Errors/Warnings
        echo "ERROR/WARNING: $message" >&2 # Output to stderr
        ;;
      2) # Info
        echo "INFO: $message"
        ;;
      3) # Debug
        echo "DEBUG: $message"
        ;;
      *)
        echo "UNKNOWN VERBOSITY LEVEL: $message"
        ;;
    esac
  fi
}

# --- Usage Examples ---

# Set verbosity to 2 (info and above)
set_debug_verbosity 2

debug_echo 1 "This is an error message."
debug_echo 2 "This is an informational message."
debug_echo 3 "This is a debug message (will not be shown with verbosity 2)."

echo ""

# Set verbosity to 3 (debug and above)
set_debug_verbosity 3

debug_echo 1 "Another error message."
debug_echo 2 "Another informational message."
debug_echo 3 "Another debug message (will be shown now)."
</example debug function>

Looking at the above example, it's custom function is named "debug_echo", where as I would want ours named "_uwu".

I also do not want to have to include that code in every script.  I would rather put it in a folder of 'bin/functions' and name it "_uwu".  Then we can source this from every script, and use it in every script without repeating our code.  By putting it in "bin/functions".

Also, unlike the example function above, all output should be color coded appropriately.  Make the output prettified with colors.  The usage of emoji and special characters in the output is also encouraged.

- When it comes to forming conditionals, the double square bracket is preferred to the single square bracket form of conditionals, even if the single bracket format would suffice.  

- If a bash script needs to fetch a setting from a configured host in the project, it should rely on fetching the configuration using the 'bin/explore-config' script to fetch setting information, rather than trying to parse configuration files directly with the likes of grep or awk.

- Many scripts are designed to be called against a specific host.  Such as the script 'bin/test-build'.  Which tests the build of a configured host by running the script against the name of the host, such as 'bin/test-build nixos-01' (with 'nixos-01' being the name of one of our hosts.).  And while this point does not represent a bash coding guide per-se, it does intend to bring up an issue with the current scripts that I wish to fix.  Many of the scripts which are designed to be called against a host name as described above, are also written to dump a list of available hosts at the bottom of those scripts --help output.  This should be removed.  We need to make a new script called 'bin/list-hosts'.  Which should do the same thing.  It should list available hosts, as determined by listing directories under the directory 'hosts'.  Directories inside of 'hosts' represent hosts that have configurations in the project, which these scripts can be called against.  Except for the 'hosts/common' directory.  Which is not a host, but rather a folder that contains shared configurations - common to all of the hosts.  That we remove code from the other scripts, and shorten the --help output of them.  And also create another tool ('list-hosts') for us to expand upon later.  Like when we add zones and tagging to hosts.  We could use the list-hosts command to list hosts with certain tags, or existing in certain zones.

- Long commands should typically be broken up into multiple lines using backslashes.  Write the scripts for humans who want to read the code, and have a 78 character limit on the width of their terminal size.  Going out of bounds is alright when needed, but should be avoided when possible.

- Use blank lines to separate logical blocks.
- Place 'if' and 'then' statements on the same line.  Same with 'for' an 'do'.  With 'else', 'elif', 'fi' and 'done' lines being on their own lines.
- Bash shebangs should be '#!/usr/bin/env bash' not '#!/usr/bin/bash'.
- Prefer bash build in commands over external utilities when possible, for performance and reduced dependencies.
- Use single quotes when no variable expansion is needed.  Use double quotes when variable expansion is required, but word splitting and globbing should be prevented.
- Avoid parsing 'ls' output.  Rather than parsing 'ls', use 'fd' or shell globs. (use 'fd' rather than 'find'.)
- Rather than using 'grep' use ripgrep ('rg' on the command line.).
- Script should properly trap and report success codes as the script runs.  The trap and echo system should report exit codes using the _uwu function described above.

The trap system should be defined in the same 'bin/functions/_uwu' script that the _uwu function is kept in.  The exit function should be named '_uwu_exit'.

Here is an example trap function:

<example trap function>
    report_exit_status() {
        local exit_code=$?
        if [ "$exit_code" -eq 0 ]; then
            echo "Script completed successfully with exit code 0."
        elif [ "$exit_code" -eq 1 ]; then
            echo "Script exited with a general error (exit code 1)."
        elif [ "$exit_code" -eq 2 ]; then
            echo "Script exited due to misuse of shell built-ins (exit code 2)."
        else
            echo "Script exited with an unexpected code: $exit_code."
        fi
    }
</example trap function>

The trap then gets defined in the script with:

<define trap>
trap 'report_exit_status' EXIT
</define trap>

Note: I am not sure if the trap defintion can be done from the sourced script 'bin/functions/_uwu' or if it has to be defined in the script that is sourcing _uwu.  Preferably we are able to define that trap in the sourced _uwu script, as it would be more DRY that way.

A very simple script using this trap system might look like this:

<example script with trap>
#!/bin/bash

report_exit_status() {
    local exit_code=$?
    if [ "$exit_code" -eq 0 ]; then
        echo "Script completed successfully with exit code 0."
    elif [ "$exit_code" -eq 1 ]; then
        echo "Script exited with a general error (exit code 1)."
    elif [ "$exit_code" -eq 2 ]; then
        echo "Script exited due to misuse of shell built-ins (exit code 2)."
    else
        echo "Script exited with an unexpected code: $exit_code."
    fi
}

trap 'report_exit_status' EXIT

echo "Starting script..."

# Command that might fail
ls -l /nonexistent_directory

# Another command
echo "Continuing script execution..."

# Exit with a specific code (optional, otherwise the last command's exit code is used)
exit 0
</example script with trap>

- Most scripts should begin with strict exit on failure using 'set -eou pipefail' at the top of the script.

- Command Substitution: Use $(command) instead of backticks `` command `` for clarity and easier nesting.
- Never Hardcode Sensitive Information: Avoid hardcoding passwords, API keys, or other sensitive data directly in scripts.
- Input Validation: Validate user input and arguments to prevent injection vulnerabilities.

Now moving on to Nix coding guidelines:

- We should keep our planned heirarchy for the project in mind, as detailed in README.md. Configurations specific to hosts go in "hosts/<hostname>/".  Static host configuration goes inside "hosts/common/<filename>.nix".  The nix configuration 'hosts/common/default.nix' should only be sourcing other configuration files from the 'hosts/common/' directory.

We also need to decide if a bit of configuration belongs in 'modules/nixos' or 'modules/home-manager/'.  Generally home-manager is for user specific tooling, workflows, and configs.  While 'nixos' is for everything else nixos specific.

The home-manager section of modules is broken up into a 'common' folder, similar to hosts.  We try to keep as much in common as possible, and delegate only user specific configs to the users.  Similar, again, to how we handle hosts.

There will be limits on these common settings though.  As the only two users the project is configured to handle is the user 'root', and another main user.  Right now this other main user is hard coded in as user 'ld'.  But this will change later as I make the project more portable.  That said, the 'root' user will not need all of the same configurations as the main user.  As the use of 'root' will be limited to more administrative workflows.  Mostly from the command line.  So when we are configuring home-manager, we typically want to ask ourselves of that feature, package, or thing: "Will this be useful to the root user?".  If the answer is yes, then likely that thing should go in 'common' under home-manager.  Unless that 'thing' is something that should in fact be specific to the root user.  THen it would be configured under 'modules/home-manager/root'.  In other cases, where that 'thing' is not useful to root, it should go under the main users home-manager config.  In this case, at this moment: 'modules/home-manager/ld'.

Now to move on to the specifics of the 'modules/nixos' folder.  This is where we do most of our configuration and abstraction.  This folder is divided into two other folders: 'profiles' and 'roles'.

Think of roles as a higher level purpose based abstraction.  They consist of profiles they import, and perhaps add configuration to.  A role might be something like a 'virtualization-server' or 'container-server', or 'web-server'.  While each of those roles would mostly be importing profiles from 'modules/nixos/profiles/services/'.  Which leads me into my next breakdown.  Under 'modules/nixos/profiles/' we have three more directories, by which we break up and organize our profiles by: 'common', 'features', 'services'.

The 'common' profile type is to house different kinds of configurations which are common to all hosts.  They are typically all included in the role 'modules/nixos/roles/common.nix' file.  And most hosts include the role 'common'.

The 'features' profile type is house configurations that relate to some basic nixos feature, or other type of configuration that is not a specific service.

While the 'services' profile type is to house configurations for different services.  For instance: 'postgresql-server', 'attic-server', 'nginx-server'.  Then we might have a role called 'web-server' which includes the service profiles 'postgresql-server', and 'nginx-server'.

There are a few other directories worth mentioning too:

The 'bin' directory.  This is where we create scripts that the user will use to work with the project, his fleet, and manage it.  Such as deployment scripts, binary cache updating scripts, key manage scripts, etc.  There is a 'functions' sub-directory under 'bin' as well, where we store scripts that are not meant to be used by the user.  But rather to be used by other scripts.

The 'secrets' folder.  This folder is were we store secrets that will be used by multiple hosts.  Such as the attic binary cache keys, or LLM API keys, etc.

The 'lib' directory is where we store tooling that the nixos can use elsewhere.  Some of the logic which might otherwise go directly in flake.nix can be abstracted into nix files in the 'lib' directory as well.  If we find parts of our configuration elsewhere is using similar code in multiple places, it might be good to turn that task into a function, put it in the 'lib' folder, and then use that library from the other configuration files.

The 'overlays' directory is for storing various overlays that the project will include over time.  Currently there are none, but the directory is there and its purpose is layed out.

The 'logs' directory is for outputting various logs to.  Currently none of the workflow scripts in 'bin' produce logging output, but I may change this later.  The 'logs' directory was used in the past more, but right now in the current version of the project it is not utilized.  This will likely change in the future though.

So this general heirarchy is very important to keep in mind when developing for this project.  It has a specific structure, and philosophy of design that we are trying hard to follow.

Moving on with some more nix guidelines:

- Avoid flake helper libraries: Libraries like flake-utils and flake-parts can add unnecessary inputs to your dependency tree. For simple use cases, prefer using plain Nix code and Nixpkgs library functions to handle system-specific outputs.
- Keep flake.nix small: Put most of the Nix code in separate, imported files rather than putting it all in your flake.nix file. This prevents the file from becoming unwieldy.
- Avoid the with keyword: The with keyword can lead to name shadowing and is harder for tooling to reason about, making your code less clear. Instead, use a let inherit expression to bring specific attributes into scope.

Do not use:
<bad with expression>
with pkgs; [ curl jq ]
</bad with expression>

Instead use:
<good let expression>
  inherit (pkgs) curl jq;
in [ curl jq ]
</good let expression>

- Quote URLs: Always wrap URLs in quotation marks. Unquoted URLs were officially deprecated because they could cause issues and reduce clarity.
- Use lib functions: Use the utility functions provided by the Nixpkgs library (lib). They provide standard, robust solutions for many common tasks, such as filtering or mapping attributes.
- Don't repeat yourself (DRY): Use functions to abstract away duplicated logic. This is crucial for avoiding repetitive code and making future modifications easier.  This is why the project has the structure it has.  To make it easy to implement DRY, and give us a fairly intuitive way to approach it and organize for it.
- Factor out common code: Pull shared Nix expressions, such as overrides or package sets, into separate files. Then, import these files in your main configurations to reuse code.
- Similar to how all bash scripts are to be ran against shellcheck to verify they pass standard tests, we also want to use some tooling on nix configuration files.

One such useful tool we should process our nix code regularly with is alejandra (similar to nixpkgs-fmt).  This tool ensures that the formatting of our nix configuration files will remain consistent across the project.

Another useful tool we should run against 'flake.nix' in the project root regularly is the tool 'deadnix'.  Which looks for orphaned or 'dead' code in the nix configuration.

A good linter, similar to shellcheck is 'statix'.  Which we want to also use and try to keep as 'happy' as possible.

Currently none of the nix code has been processed with any of the mentioned tools.  And there are issues.  However, the project is currently functional.  So will have to tackle processing the nix code with these tools at a future date.

If at any point we need to make our own nix packages for whatever reason, we should lint them with 'nixpkgs-hammering'.  An opinionated nixpkgs linter.

- Write clear, meaningful names: Choose descriptive names for variables, functions, and attributes that explain their purpose and intent. This reduces the need for extensive comments.
- Keep functions small: Following the single-responsibility principle helps keep your functions simple and easy to understand. This improves readability and simplifies testing.
- Comment verbosely.  Explain the 'why' behind code, especially for complex or unusual logic. But also include comments to explain the flow of the code, and the general basics of what is being done at point.
- Use a consistent style: Choose a style.  We have gone with the alejandra linter, so should adhere to their style guide and apply it consistently throughout your code. This includes formatting, naming, and structuring modules. 

I think that is about all I have to start with.

I would like you to ask me clarifying questions, if you can think of any that would aid in our boot strapping of a set of style guides for our code.

Then when you think you have enough to implement the style guides in an accurate way, representing at the very minimum my ideas above, then let me know.  And I will then make a decision to either dive deeper first, or to let you create the drafts.
