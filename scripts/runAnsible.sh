#!/bin/sh

# Exit immediately if a simple command exits with a nonzero exit value
set -e

echo "Running Ansible playbooks..."
ansible-playbook -i ansible/inventory.ini ansible/playbook1.yml
ansible-playbook -i ansible/inventory.ini ansible/playbook2.yml
ansible-playbook -i ansible/inventory.ini ansible/playbook3.yml
ansible-playbook -i ansible/inventory.ini ansible/playbook4.yml
ansible-playbook -i ansible/inventory.ini ansible/playbook5.yml
