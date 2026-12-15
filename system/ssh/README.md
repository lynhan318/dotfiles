# sshd: key-only, LAN-only

`05-hardening.conf` here is the source of truth for
`/etc/ssh/sshd_config.d/05-hardening.conf`. /etc is root-owned, so it is copied,
not symlinked.

What you get: public-key login only (no passwords, no root), only user `kevin`,
port 22 reachable only from the home LAN (`10.0.0.0/23`), and failed attempts
throttled by OpenSSH's built-in PerSourcePenalties.

## Install

Do step 1 first. Passwords are off, so without a key in place nobody can log
in, including you.

```sh
# 1. On the device you will connect FROM, print its public key (make one with
#    `ssh-keygen -t ed25519` if it has none):
#        cat ~/.ssh/id_ed25519.pub
#    Then on THIS machine, append that line:
mkdir -p ~/.ssh && chmod 700 ~/.ssh
echo 'ssh-ed25519 AAAA... you@laptop' >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys

# 2. Config, then check it. If sshd -t prints anything, stop and fix it.
sudo install -Dm644 ~/.dotfiles/system/ssh/05-hardening.conf /etc/ssh/sshd_config.d/05-hardening.conf
sudo sshd -t

# 3. Firewall: allow 22 from the LAN only. ufw is already active and denies
#    everything else incoming.
sudo ufw allow from 10.0.0.0/23 to any port 22 proto tcp comment 'ssh from LAN'

# 4. sshd.service is masked (symlinked to /dev/null); unmask, then start it
#    and enable it at boot.
sudo systemctl unmask sshd.service && sudo systemctl enable --now sshd.service
```

## First connection

From the other device:

```sh
ssh kevin@10.0.0.72
```

It will ask you to trust the host key. Accept only if the fingerprint matches
this machine's, which you can print here with:

```sh
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

Check it from this machine, not over the connection you are verifying.
The wifi address can change; give this machine a DHCP reservation on the
router so `10.0.0.72` stays put.

## Checking on it

```sh
journalctl -u sshd -f          # logins, with the key fingerprint used
sudo ufw status numbered       # firewall rules
sudo sshd -T | less            # every effective setting
```

## Reaching it from outside the house

Don't forward port 22 on the router. Use Tailscale: this machine and the remote
computer join a private network (a "tailnet") that only devices signed into
your account can be on. They connect through NAT on both sides, so no router
port is opened and nothing is exposed to the internet. Getting a shell then
needs both tailnet membership and your SSH key.

```sh
# On THIS machine
sudo pacman -S tailscale
sudo systemctl enable --now tailscaled
sudo tailscale up            # prints a login URL; sign in with your account

# Allow SSH arriving over the tailnet (tailscale0), regardless of which
# wifi either machine is on.
sudo ufw allow in on tailscale0 to any port 22 proto tcp comment 'ssh over tailscale'

tailscale status             # shows this machine's name and 100.x.y.z address
```

On the remote computer, install Tailscale (https://tailscale.com/download, any
OS) and sign in with the **same account**. Its public key must be in
`~/.ssh/authorized_keys` here, same as step 1 above. Then, from anywhere:

```sh
ssh kevin@<machine-name>     # MagicDNS name from `tailscale status`
ssh kevin@100.x.y.z          # or the tailnet address
```

Hardening for the tailnet itself:

- Turn on 2FA for the account you sign into Tailscale with. That account now
  decides which devices join your network.
- In the admin console (https://login.tailscale.com/admin/machines), check that
  only your devices are listed. Leave key expiry on; re-authenticating every
  180 days is the price of a stolen laptop not staying on your network forever.
- Use plain OpenSSH as set up here, not `tailscale up --ssh`. Tailscale SSH
  replaces key auth with tailnet identity, which drops one of the two layers.

## Undo

```sh
sudo systemctl disable --now sshd.service && sudo systemctl mask sshd.service
sudo ufw delete allow from 10.0.0.0/23 to any port 22 proto tcp
sudo rm /etc/ssh/sshd_config.d/05-hardening.conf
```
