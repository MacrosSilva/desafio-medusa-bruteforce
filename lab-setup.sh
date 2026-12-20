#!/usr/bin/env bash
# Lab Medusa (brute force SSH local) - roda como ROOT na Kali.
# Alvo: 127.0.0.1 (nada sai da VM). Fins educacionais (DIO Santander Ciberseguranca).
set +e

echo ">> Atualizando indices (ok se falhar sem rede)..."
apt-get update -y || true

echo ">> Garantindo medusa e servidor SSH..."
command -v medusa >/dev/null 2>&1 || apt-get install -y medusa || true
command -v sshd   >/dev/null 2>&1 || apt-get install -y openssh-server || true

echo ">> Criando usuario-alvo 'vitima' com senha fraca proposital..."
id vitima >/dev/null 2>&1 || useradd -m -s /bin/bash vitima
echo 'vitima:qwerty123' | chpasswd

echo ">> Habilitando login por senha e subindo o SSH..."
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl enable --now ssh 2>/dev/null || service ssh start
systemctl restart ssh 2>/dev/null || service ssh restart

echo ">> Gerando wordlists em /home/kali/lab-medusa..."
install -d -o kali -g kali /home/kali/lab-medusa
printf 'admin\nroot\nvitima\nteste\n' > /home/kali/lab-medusa/usuarios.txt
printf '123456\nsenha\nadmin\nqwerty123\nkali\nletmein\n' > /home/kali/lab-medusa/senhas.txt
chown kali:kali /home/kali/lab-medusa/usuarios.txt /home/kali/lab-medusa/senhas.txt

echo ">> Verificacoes:"
echo -n "   medusa: "; command -v medusa || echo "FALTOU"
echo -n "   sshd ativo: "; (systemctl is-active ssh 2>/dev/null || service ssh status >/dev/null 2>&1 && echo active) || echo "inativo"
echo -n "   porta 22: "; (ss -ltn 2>/dev/null | grep -q ':22 ' && echo "ouvindo") || echo "nao"
echo "LAB_PRONTO"
