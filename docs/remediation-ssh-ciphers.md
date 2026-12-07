# Remediation: SSH ciphers

**Recommendation:** Appropriate ciphers should be used for SSH (Low)

**Before:** `chacha20-poly1305@openssh.com,aes128-ctr,aes192-ctr,aes256-ctr,aes128-gcm@openssh.com,aes256-gcm@openssh.com`

**Action:** drop-in at `/etc/ssh/sshd_config.d/99-ciphers.conf` restricting ciphers, MACs, and Kex.
Validated with `sshd -t` before `systemctl reload ssh`.

**After:** `aes256-ctr,aes192-ctr,aes128-ctr`

**Verification:** new SSH session established from the host after the reload; no lockout.

## False positives observed

Four recommendations on `/etc/shadow`, `/etc/shadow-`, `/etc/gshadow`, `/etc/gshadow-` claimed
permissions were too permissive. All four were already `640 root:shadow` on the guest, which satisfies
the control. The assessment appears to have compared against a `000` baseline (Fedora's convention)
rather than Ubuntu's. Worth tuning before trusting the count.

