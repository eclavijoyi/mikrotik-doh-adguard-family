# DNS-over-HTTPS (DoH) con AdGuard Family en MikroTik  
Configuración automatizada de DoH en MikroTik RouterOS 7.x utilizando **AdGuard Family Protection**, con instalación de certificados, validación estricta TLS, verificación periódica del servidor DoH y fallback seguro para garantizar siempre disponibilidad de DNS.

---

## 🚀 Características

- ✔ DNS-over-HTTPS (DoH) completamente cifrado
- ✔ Servidor DoH: **AdGuard Family** (bloqueo de contenido adulto, malware, phishing y rastreadores)
- ✔ Descarga e instalación automática de certificados CA
- ✔ Verificación automática del servidor DoH cada 15 minutos
- ✔ Fallback inteligente a DNS normal si DoH deja de responder
- ✔ Log de eventos para depuración
- ✔ Script listo para importar (`dns-doh-adguard-family.rsc`)

---

## 📁 Estructura del repositorio

```
/
├─ dns-doh-adguard-family.rsc   # Script completo para MikroTik
├─ README.md                    # Este archivo
```

---

## 🛠 Requisitos

- Router MikroTik con **RouterOS 7.x**
- Acceso WinBox / WebFig / SSH
- Conexión a Internet para descargar certificados CA

---

## 📥 Instalación

1. Sube el archivo `dns-doh-adguard-family.rsc` al router (WinBox → Files o SFTP).
2. Ejecuta el comando:

```rsc
/import dns-doh-adguard-family.rsc
```

3. Opcional: limpia la caché DNS

```rsc
/ip dns cache flush
```

¡Listo! Tu RouterOS ahora utiliza DoH seguro con AdGuard Family.

---

## 🔧 ¿Qué hace este script?

### ✔ 1. Descarga certificados CA actualizados
Permite validar correctamente la conexión HTTPS hacia el servidor DoH:

```rsc
/tool fetch url=https://curl.se/ca/cacert.pem
```

### ✔ 2. Importa los certificados en el router
```rsc
/certificate import file-name=cacert.pem passphrase=""
```

### ✔ 3. Activa AdGuard Family como servidor DoH
```rsc
/ip dns
set allow-remote-requests=yes     use-doh-server=https://dns-family.adguard-dns.com/dns-query     verify-doh-cert=yes     servers=""
```

### ✔ 4. Scheduler (cada 15 minutos)
El script programado:

- Envía una consulta de prueba hacia AdGuard Family en formato DoH JSON  
- Si responde correctamente → mantiene DoH activo  
- Si NO responde → desactiva DoH y vuelve a DNS normal  
- Registra un mensaje en `/log`  

De esta forma NUNCA te quedas sin resolución DNS.

---

## 🧪 Pruebas recomendadas

### 🔹 Verificar que DoH esté activo
```rsc
/ip dns print
```

Debe verse:
```
use-doh-server=https://dns-family.adguard-dns.com/dns-query
verify-doh-cert=yes
```

### 🔹 Probar resolución DNS
```rsc
/tool dns-query name=google.com
```

### 🔹 Ver logs relacionados con DoH
```rsc
/log print where message~"DoH"
```

### 🔹 Confirmar funcionamiento del scheduler
Debe aparecer un log cada 15 minutos diciendo:
```
[DoH] AdGuard Family funcionando correctamente
```
o  
```
[DoH] AdGuard Family NO responde. DoH desactivado
```

---

## 🆘 Troubleshooting

### ❌ No funciona la navegación después de activar DoH  
Desactiva DoH temporalmente:
```rsc
/ip dns set use-doh-server=""
```

### ❌ Problemas con certificados  
Verifica que el archivo se haya descargado:
```rsc
/file print
```

### ❌ El scheduler marca errores  
Causas comunes:
- Firewall bloqueando HTTPS (puerto 443)
- Reloj del router desincronizado → activa NTP
- Problemas con el servidor de AdGuard

### Activar NTP:
```rsc
/system ntp client set enabled=yes
/system ntp client servers add address=time.google.com
```

---

## 📚 Recursos

- AdGuard Family DNS: https://adguard-dns.com/en/public-dns.html  
- MikroTik DoH Docs: https://help.mikrotik.com/docs/  

---

## 📄 Licencia

Este proyecto está bajo licencia **MIT**.  
Puedes modificarlo y usarlo libremente.

---

## 👤 Autor

Configuración generada por ChatGPT para **Edward Clavijo**.  
¿Necesitas una versión para Cloudflare Family, NextDNS o DoH-OT?  
Pídelo y te la preparo.
