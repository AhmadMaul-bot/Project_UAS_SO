#!/usr/bin/env bash
# Bukti hardening (jalankan sebelum dan sesudah; simpan keluaran ke hasil/hardening-<label>.txt)
# Pakai: bash scripts/cek-hardening.sh sebelum|sesudah
source "$HOME/proyek-uas/env.sh"; L="${1:?sebelum|sesudah}"
{
bukti "hardening-$L"
echo "--- SSH efektif"; sudo sshd -T | grep -E '^(passwordauthentication|permitrootlogin|pubkeyauthentication|maxauthtries|x11forwarding)'
echo "--- UFW"; sudo ufw status verbose | head -n 14
echo "--- Port mendengar (host)"; sudo ss -tulpn | grep LISTEN
echo "--- Paket tertunda"; apt list --upgradable 2>/dev/null | tail -n +2 | wc -l
echo "--- Container: user, privilege, rootfs, cap, secopt, port"
for c in $(docker ps -q); do docker inspect -f '{{.Name}} | User={{.Config.User}} | Priv={{.HostConfig.Privileged}} | ReadOnly={{.HostConfig.ReadonlyRootfs}} | CapDrop={{.HostConfig.CapDrop}} | SecOpt={{.HostConfig.SecurityOpt}} | Ports={{.NetworkSettings.Ports}}' $c; docker exec $c id 2>/dev/null | sed 's/^/   id: /'; done
echo "--- Image dipakai"; docker ps --format '{{.Names}} {{.Image}}'
echo "--- Izin data & rahasia"; stat -c '%a %U %n' "$HOME/proyek-uas" "$HOME/proyek-uas/secrets"/* 2>/dev/null
} 2>&1 | tee "$HOME/proyek-uas/hasil/hardening-$L.txt"
echo "Jalankan juga: curl -m 3 http://IP_VM:8080  (dari Windows) untuk port yang tidak boleh terjangkau"
