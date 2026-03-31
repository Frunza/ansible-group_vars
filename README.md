# Ansible group_vars

## Goal

Explore how to use *group_vars* in `Ansible`.

Note: `Ansible` needs SSH access to the target machine. You can find out how to configure SSH access in the docker container at [https://github.com/Frunza/configure-docker-container-with-ssh-access](https://github.com/Frunza/configure-docker-container-with-ssh-access)

## Prerequisites

A Linux or MacOS machine for local development. If you are running Windows, you first need to set up the *Windows Subsystem for Linux (WSL)* environment.

You need `docker cli` on your machine for testing purposes, and/or on the machines that run your pipeline.
You can verify this by running the following command:
```sh
docker --version
```

A few virtual machines that you can use for testing. Make sure that you already have a docker container with SSH access to all of the virtual machines.

## Basic understanding

In `Ansible` we can create a directory named *group_vars* and put files with variables in there. Those files will be picked up automatically by `Ansible` and made available by following certain rules. Let's test out some of the options that we have.

## Trying things out

In the directory named *group_vars*, let's first create a file named *all.yml* with the following content:
```yaml
# group_vars/all.yml
apiKey: my API key value
```
Let's now create an inventory file with the following content:
```sh
# ansible/inventory.ini
[group1]
192.168.2.1
```
We can now create a playbook:
```yaml
# ansible/playbook1.yml
- name: Playbook 1
  hosts:
    - group1
  vars:
    playbook1localVariable1: 123
  tasks:
    - name: Run command for playbook 1 local variable 1
      command: echo "Echoing playbook 1 local variable 1 -> {{ playbook1localVariable1 }}"
    - name: Run command for API key
      command: echo "Echoing API key -> {{ apiKey }}"
```
to echo the variables we want to test out. We also added a local variable. to run it we can call:
```sh
ansible-playbook -i ansible/inventory.ini ansible/playbook1.yml
```
The output is:
```sh
PLAY [Playbook 1] *********************************************************************************************************

TASK [Gathering Facts] ****************************************************************************************************
ok: [192.168.2.1]

TASK [Run command for playbook 1 local variable 1] ************************************************************************
changed: [192.168.2.1]

TASK [Run command for API key] ********************************************************************************************
changed: [192.168.2.1]

PLAY RECAP ****************************************************************************************************************
192.168.2.1               : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```
It is helpful to see that everything works, but we do not see the content of the *echo*. Let's add an extra flag when we call the playbook:
```sh
ansible-playbook -i ansible/inventory.ini ansible/playbook1.yml -v
```
Now we get the following:
```sh
PLAY [Playbook 1] *********************************************************************************************************

TASK [Gathering Facts] ****************************************************************************************************
ok: [192.168.2.1]

TASK [Run command for playbook 1 local variable 1] ************************************************************************
changed: [192.168.2.1] => {"changed": true, "cmd": ["echo", "Echoing playbook 1 local variable 1 -> 123"], "delta": "0:00:00.002565", "end": "2026-03-31 18:52:40.649017", "msg": "", "rc": 0, "start": "2026-03-31 18:52:40.646452", "stderr": "", "stderr_lines": [], "stdout": "Echoing playbook 1 local variable 1 -> 123", "stdout_lines": ["Echoing playbook 1 local variable 1 -> 123"]}

TASK [Run command for API key] ********************************************************************************************
changed: [192.168.2.1] => {"changed": true, "cmd": ["echo", "Echoing API key -> my API key value"], "delta": "0:00:00.002882", "end": "2026-03-31 18:52:41.079193", "msg": "", "rc": 0, "start": "2026-03-31 18:52:41.076311", "stderr": "", "stderr_lines": [], "stdout": "Echoing API key -> my API key value", "stdout_lines": ["Echoing API key -> my API key value"]}

PLAY RECAP ****************************************************************************************************************
192.168.2.1               : ok=3    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0
```
If we are interested in the output, this is very helpful. We are now sure that the variables we defined were printed correctly.
Let's try to break stuff by changing the playbook to:
```yaml
- name: Playbook 1
  hosts:
    - group1
  vars:
    playbook1localVariable1: 123
  tasks:
    - name: Run command for playbook 1 local variable 1
      command: echo "Echoing playbook 1 local variable 1 -> {{ aaaaa }}"
    - name: Run command for API key
      command: echo "Echoing API key -> {{ bbbbbb }}"
```
, and call it using:
```sh
ansible-playbook -i ansible/inventory.ini ansible/playbook1.yml
```
This returns:
```sh
PLAY [Playbook 1] *********************************************************************************************************

TASK [Gathering Facts] ****************************************************************************************************
ok: [192.168.2.1]

TASK [Run command for playbook 1 local variable 1] ************************************************************************
fatal: [192.168.2.1]: FAILED! => {"msg": "The task includes an option with an undefined variable. The error was: 'aaaaa' is undefined. 'aaaaa' is undefined\n\nThe error appears to be in '/app/ansible/playbook1.yml': line 20, column 7, but may\nbe elsewhere in the file depending on the exact syntax problem.\n\nThe offending line appears to be:\n\n  tasks:\n    - name: Run command for playbook 1 local variable 1\n      ^ here\n"}

PLAY RECAP ****************************************************************************************************************
192.168.2.1               : ok=1    changed=0    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```
So this is enough to figure out if things do not work. From here on I will skip the output, since the errors explain the situation good enough; we already checked how the success output looks like.

Up until now we saw how we can use the *all.yml* file to make it available everywhere.

Another rule that `Ansible` uses is that it picks up variables found in a file with the same name as the host group we are using. Let's try this out by creating a file named *group1.yml* with the following content:
```yaml
# group_vars/group1.yml
group1Variable1: my group1 variable value
```
If we now update our first playbook to:
```yaml
# ansible/playbook1.yml
- name: Playbook 1
  hosts:
    - group1
  vars:
    playbook1localVariable1: 123
  tasks:
    - name: Run command for playbook 1 local variable 1
      command: echo "Echoing playbook 1 local variable 1 -> {{ playbook1localVariable1 }}"
    - name: Run command for group 1 variable 1
      command: echo "Echoing group 1 variable 1 -> {{ group1Variable1 }}"
    - name: Run command for API key
      command: echo "Echoing API key -> {{ apiKey }}"
```
, we can now print the variable from *group1.yml*, which is picked up automatically by `Ansible` because this playbook uses the *group1* in the list of hosts.

Let's create another testing playbook:
```yaml
# ansible/playbook2.yml
- name: Playbook 2
  hosts:
    - 192.168.2.2
  vars:
    playbook2localVariable1: abc
  tasks:
    - name: Run command for playbook 2 local variable 1
      command: echo "Echoing playbook 2 local variable 1 -> {{ playbook2localVariable1 }}"
    - name: Run command for API key
      command: echo "Echoing API key -> {{ apiKey }}"
```
Since here we specify the IP in the hosts section, we can only access a local variables and the variables available in the *all.yml* file. If we try to access the variable from *group1.yml*, it will not work, because the host from this playbook is not part of *group1*, so the variables from *group1.yml* will not automatically be picked up by `Ansible`.

Let's create a new group for variables:
```yaml
# group_vars/group2.yml
group2Variable1: my group2 variable value
```
, and add a group with the same name in the inventory file:
```sh
# ansible/inventory.ini
[group1]
192.168.2.1

[group2]
192.168.2.2
```

Let's now create another testing playbook:
```yaml
# ansible/playbook3.yml
- name: Playbook 3
  hosts:
    - group1
    - group2
  vars:
    playbook3localVariable1: abc
  tasks:
    - name: Run command for playbook 3 local variable 1
      command: echo "Echoing playbook 3 local variable -> {{ playbook3localVariable1 }}"
    - name: Run command for group 1 variable 1
      command: echo "Echoing group 1 variable 1 -> {{ group1Variable1 }}"
    - name: Run command for group 2 variable 1
      command: echo "Echoing group 2 variable 1 -> {{ group2Variable1 }}"
    - name: Run command for API key
      command: echo "Echoing API key -> {{ apiKey }}"
```
, and run it with:
```sh
ansible-playbook -i ansible/inventory.ini ansible/playbook3.yml
```
The output is:
```sh
PLAY [Playbook 3] *********************************************************************************************************

TASK [Gathering Facts] ****************************************************************************************************
ok: [192.168.2.2]
ok: [192.168.2.1]

TASK [Run command for playbook 3 local variable 1] ************************************************************************
changed: [192.168.2.2]
changed: [192.168.2.1]

TASK [Run command for group 1 variable 1] *********************************************************************************
fatal: [192.168.2.2]: FAILED! => {"msg": "The task includes an option with an undefined variable. The error was: 'group1Variable1' is undefined. 'group1Variable1' is undefined\n\nThe error appears to be in '/app/ansible/playbook3.yml': line 11, column 7, but may\nbe elsewhere in the file depending on the exact syntax problem.\n\nThe offending line appears to be:\n\n      command: echo \"Echoing playbook 3 local variable -> {{ playbook3localVariable1 }}\"\n    - name: Run command for group 1 variable 1\n      ^ here\n"}
changed: [192.168.2.1]

TASK [Run command for group 2 variable 1] *********************************************************************************
fatal: [192.168.2.1]: FAILED! => {"msg": "The task includes an option with an undefined variable. The error was: 'group2Variable1' is undefined. 'group2Variable1' is undefined\n\nThe error appears to be in '/app/ansible/playbook3.yml': line 13, column 7, but may\nbe elsewhere in the file depending on the exact syntax problem.\n\nThe offending line appears to be:\n\n      command: echo \"Echoing group 1 variable 1 -> {{ group1Variable1 }}\"\n    - name: Run command for group 2 variable 1\n      ^ here\n"}

PLAY RECAP ****************************************************************************************************************
192.168.2.1               : ok=3    changed=2    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
192.168.2.2               : ok=2    changed=1    unreachable=0    failed=1    skipped=0    rescued=0    ignored=0
```
The variables we are trying to access are not accessible for all hosts because hosts from each group can access variables accessible for that group, so for example the host from *group2* cannot access the variable from *group1*. There are ways to address this: we can create more playbooks dedicated to a specific group of hosts, or we can add conditions to your current playbook, so that tasks are run on hosts under certain conditions only, which would look like:
```yaml
# ansible/playbook3.yml
- name: Playbook 3
  hosts:
    - group1
    - group2
  vars:
    playbook3localVariable1: abc
  tasks:
    - name: Run command for playbook 3 local variable 1
      command: echo "Echoing playbook 3 local variable -> {{ playbook3localVariable1 }}"
    - name: Run command for group 1 variable 1
      command: echo "Echoing group 1 variable 1 -> {{ group1Variable1 }}"
      when: "'group1' in group_names"
    - name: Run command for group 2 variable 1
      command: echo "Echoing group 2 variable 1 -> {{ group2Variable1 }}"
      when: "'group2' in group_names"
    - name: Run command for API key
      command: echo "Echoing API key -> {{ apiKey }}"
```
The output of this is:
```sh
PLAY [Playbook 3] *********************************************************************************************************

TASK [Gathering Facts] ****************************************************************************************************
ok: [192.168.2.2]
ok: [192.168.2.1]

TASK [Run command for playbook 3 local variable 1] ************************************************************************
changed: [192.168.2.2]
changed: [192.168.2.1]

TASK [Run command for group 1 variable 1] *********************************************************************************
skipping: [192.168.2.2]
changed: [192.168.2.1]

TASK [Run command for group 2 variable 1] *********************************************************************************
skipping: [192.168.2.1]
changed: [192.168.2.2]

TASK [Run command for API key] ********************************************************************************************
changed: [192.168.2.2]
changed: [192.168.2.1]

PLAY RECAP ****************************************************************************************************************
192.168.2.1               : ok=4    changed=3    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
192.168.2.2               : ok=4    changed=3    unreachable=0    failed=0    skipped=1    rescued=0    ignored=0
```
Here we can see that some tasks are skipped when the conditions are not fulfilled.

In `Ansible` we can also merge more host groups. Let's update our inventory file:
```sh
# ansible/inventory.ini
[group1]
192.168.2.1

[group2]
192.168.2.2

[group3:children]
group1
group2
```
Note the syntax. Let's create a playbook to use this new group:
```yaml
# ansible/playbook4.yml
- name: Playbook 4
  hosts:
    - group3
  vars:
    playbook4localVariable1: abc
  tasks:
    - name: Run command for playbook 4 local variable 1
      command: echo "Echoing playbook 4 local variable 1 -> {{ playbook4localVariable1 }}"
    - name: Run command for group 1 variable 1
      command: echo "Echoing group 1 variable 1 -> {{ group1Variable1 }}"
    - name: Run command for group 2 variable 1
      command: echo "Echoing group 2 variable 1 -> {{ group2Variable1 }}"
    - name: Run command for API key
      command: echo "Echoing API key -> {{ apiKey }}"
```
If we run this playbook, some tasks will be successful, but others will fail for the same reason as before. Even if we try to hide *group1* and *group2* under *group3*, `Ansible` will still check each host and what groups it belongs to and what variables it automatically loads for it.

Up until now we looked into how to use variables that are automatically loaded by `Ansible`. Another way is to load variable files explicitly. Let's create a new playbook to demonstrate this:
```yaml
# ansible/playbook5.yml
- name: Playbook 5
  hosts:
    - group1
  vars:
    playbook5localVariable1: abc
  vars_files:
    - group_vars/group2.yml
  tasks:
    - name: Run command for playbook 5 local variable 1
      command: echo "Echoing playbook 5 local variable 1 -> {{ playbook5localVariable1 }}"
    - name: Run command for group 1 variable 1
      command: echo "Echoing group 1 variable 1 -> {{ group1Variable1 }}"
    - name: Run command for group 2 variable 1
      command: echo "Echoing group 2 variable 1 -> {{ group2Variable1 }}"
    - name: Run command for API key
      command: echo "Echoing API key -> {{ apiKey }}"
```
In this playbook we get the variables from *all.yml* and *group1.yml* automatically by `Ansible`. To make the variables from *group2.yml* accessible we can just import the variables files with the following:
```yaml
  vars_files:
    - group_vars/group2.yml
```

## Conclusion

With all of this in mind, you now understand how important it is to structure your hosts in a way that makes sense for you, so that you can benefit the most from what `Ansible` does for you.
