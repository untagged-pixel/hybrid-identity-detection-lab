# Defender for Cloud recommendations - lab-ubuntu

Total: 62

- High: 4
- Medium: 5
- Low: 53

Mostly CIS-style host baseline findings on a fresh minimal install. Two are High and are
about patch/update management rather than file permissions.

| Severity | Recommendation | Resource |
|---|---|---|
| High | Machines should be configured to periodically check for missing system updates | lab-ubuntu |
| High | Microsoft Defender for Resource Manager should be enabled | <SUBSCRIPTION_ID> |
| High | Microsoft Defender for Storage plan should be enabled with Malware Scanning and Sensitive Data Threat Detection | <SUBSCRIPTION_ID> |
| High | There should be more than one owner assigned to subscriptions | <SUBSCRIPTION_ID> |
| Medium | Authentication to Linux machines should require SSH keys | lab-ubuntu |
| Medium | Email notification to subscription owner for high severity alerts should be enabled | <SUBSCRIPTION_ID> |
| Medium | Storage account should use a private link connection | abc123123123 |
| Medium | Storage accounts should prevent shared key access | abc123123123 |
| Medium | Storage accounts should restrict network access using virtual network rules | abc123123123 |
| Low | /etc/gshadow file permissions should be set to 0400 | lab-ubuntu |
| Low | /etc/gshadow- file permissions should be set to 0400 | lab-ubuntu |
| Low | /etc/shadow file permissions should be set to 0400 | lab-ubuntu |
| Low | /etc/shadow- file permissions should be set to 0400 | lab-ubuntu |
| Low | Access to the root account via su should be restricted to the 'root' group | lab-ubuntu |
| Low | All bootloaders should have password protection enabled. | lab-ubuntu |
| Low | Appropriate ciphers should be used for SSH. (Ciphers aes128-ctr,aes192-ctr,aes256-ctr) | lab-ubuntu |
| Low | Disable support for RDS. | lab-ubuntu |
| Low | Disable the installation and use of file systems that are not required (cramfs) | lab-ubuntu |
| Low | Disable the installation and use of file systems that are not required (freevxfs) | lab-ubuntu |
| Low | Disable the installation and use of file systems that are not required (hfs) | lab-ubuntu |
| Low | Disable the installation and use of file systems that are not required (hfsplus) | lab-ubuntu |
| Low | Disable the installation and use of file systems that are not required (jffs2) | lab-ubuntu |
| Low | Email notification for high severity alerts should be enabled | <SUBSCRIPTION_ID> |
| Low | Ensure DCCP is disabled | lab-ubuntu |
| Low | Ensure SCTP is disabled | lab-ubuntu |
| Low | Ensure SSH LoginGraceTime is set to one minute or less. | lab-ubuntu |
| Low | Ensure SSH access is limited | lab-ubuntu |
| Low | Ensure TIPC is disabled | lab-ubuntu |
| Low | Ensure auditd service is enabled | lab-ubuntu |
| Low | Ensure core dumps are restricted. | lab-ubuntu |
| Low | Ensure default deny firewall policy | lab-ubuntu |
| Low | Ensure lockout for failed password attempts is configured. | lab-ubuntu |
| Low | Ensure logger configuration files are restricted. | lab-ubuntu |
| Low | Ensure minimum days between password changes is 7 or more. | lab-ubuntu |
| Low | Ensure mounting of USB storage devices is disabled | lab-ubuntu |
| Low | Ensure only approved MAC algorithms are used | lab-ubuntu |
| Low | Ensure packet redirect sending is disabled. | lab-ubuntu |
| Low | Ensure password creation requirements are configured. | lab-ubuntu |
| Low | Ensure password expiration is 365 days or less. | lab-ubuntu |
| Low | Ensure password reuse is limited. | lab-ubuntu |
| Low | Ensure permissions on /etc/cron.d are configured. | lab-ubuntu |
| Low | Ensure permissions on /etc/cron.daily are configured. | lab-ubuntu |
| Low | Ensure permissions on /etc/cron.hourly are configured. | lab-ubuntu |
| Low | Ensure permissions on /etc/cron.monthly are configured. | lab-ubuntu |
| Low | Ensure permissions on /etc/cron.weekly are configured. | lab-ubuntu |
| Low | Ensure permissions on /etc/ssh/sshd_config are configured. | lab-ubuntu |
| Low | Ensure permissions on bootloader config are configured | lab-ubuntu |
| Low | Ensure that the SSH ClientAliveInterval is configured | lab-ubuntu |
| Low | Ensure that the allowed groups for SSH are configured | lab-ubuntu |
| Low | Ensure that the denied groups for SSH are configured | lab-ubuntu |
| Low | Ensure that the denied users for SSH are configured | lab-ubuntu |
| Low | Ensure the maximum days between password changes is configured | lab-ubuntu |
| Low | Logging of martian packets (those with impossible addresses) should be enabled for all interfaces. (net.ipv4.conf.all.log_martians = 1) and (net.ipv4.conf.default.log_martians = 1) | lab-ubuntu |
| Low | Performing source validation by reverse path should be enabled for all interfaces. (net.ipv4.conf.all.rp_filter = 1) | lab-ubuntu |
| Low | Remove unnecessary accounts | lab-ubuntu |
| Low | Root login via SSH should be disabled. - '/etc/ssh/sshd_config PermitRootLogin = no' | lab-ubuntu |
| Low | SSH must be configured and managed to meet best practices. - '/etc/ssh/sshd_config Protocol = 2' | lab-ubuntu |
| Low | SSH warning banner should be enabled. - '/etc/ssh/sshd_config Banner = /etc/issue.net' | lab-ubuntu |
| Low | Sending ICMP redirects should be disabled for all interfaces. (net.ipv4.conf.default.accept_redirects = 0) and (net.ipv4.conf.all.accept_redirects = 0) | lab-ubuntu |
| Low | Subscriptions should have a contact email address for security issues | <SUBSCRIPTION_ID> |
| Low | The default setting for accepting source routed packets should be disabled for network interfaces. (net.ipv4.conf.default.accept_source_route = 0) | lab-ubuntu |
| Low | The default umask for all users should be set to 077 in login.defs | lab-ubuntu |
