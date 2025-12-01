# ================================
# DNS-over-HTTPS (DoH)
# AdGuard Family Protection
# MikroTik RouterOS 7.x
# ================================

# 1. Descargar certificados CA
/tool fetch url=https://curl.se/ca/cacert.pem

# 2. Importar certificados CA
/certificate import file-name=cacert.pem passphrase=""

# 3. Configurar DNS-over-HTTPS con AdGuard Family
/ip dns
set allow-remote-requests=yes \
    use-doh-server=https://dns-family.adguard-dns.com/dns-query \
    verify-doh-cert=yes \
    servers="1.1.1.1,8.8.8.8"

# 4. Scheduler para verificar servidor DoH cada 15 minutos
/system scheduler
add name=check-doh-server interval=15m on-event="\
    # Inicialmente asumimos que DoH está funcionando\r\
    \n:local running yes;\r\
    \n# Dominio de prueba (puede ser cualquiera)\r\
    \n:local domain \"example.com\";\r\
    \n# URL de prueba usando AdGuard Family (DNS JSON)\r\
    \n:local url \"https://dns-family.adguard-dns.com/resolve?name=\$domain&type=A\";\r\
    \n\r\
    \n# Intentar resolver\r\
    \n:do {\r\
    \n    /tool fetch url=\$url output=none dst-path=dohtest http-header-field=accept:application/dns-json\r\
    \n} on-error={:set running no}\r\
    \n\r\
    \n# Si funciona, mantener DoH activo\r\
    \n:if (\$running = yes) do={\r\
    \n    /ip dns set servers=\"\" use-doh-server=\"https://dns-family.adguard-dns.com/dns-query\" verify-doh-cert=yes;\r\
    \n    :log warning \"[DoH] AdGuard Family funcionando correctamente\";\r\
    \n} else={\r\
    \n# Si falla, apagar DoH y usar DNS normal\r\
    \n    /ip dns set use-doh-server=\"\";\r\
    \n    :log warning \"[DoH] AdGuard Family NO responde. DoH desactivado\";\r\
    \n}\r\
    \n" \
    policy=ftp,reboot,read,write,policy,test,password,sniff,sensitive,romon

# 5. Scheduler para actualización automática mensual de certificados CA
/system scheduler
add name=update-ca-certs interval=30d start-time=03:00:00 on-event="\
    :log info \"[CA] Iniciando actualización de certificados CA\";\r\
    \n:do {\r\
    \n    /tool fetch url=\"https://curl.se/ca/cacert.pem\" dst-path=\"cacert.pem\" mode=https;\r\
    \n    /certificate import file-name=\"cacert.pem\" passphrase=\"\";\r\
    \n    :log info \"[CA] Certificados CA actualizados correctamente\";\r\
    \n} on-error={\r\
    \n    :log warning \"[CA] Error al actualizar certificados CA\";\r\
    \n}\r\
    \n" \
    policy=ftp,reboot,read,write,policy,test,password,sniff,sensitive,romon
# ================================
# Fin del script
# ================================
