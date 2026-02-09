# Guia para Rodar App Flutter via Wi-Fi

Este guia explica como conectar o telemóvel e rodar a aplicação comunicando com o backend local.

## 1. Preparação da Rede
* Certifica-te de que o **Telemóvel** e o **Computador** estão na mesma rede Wi-Fi.
* **IP do Computador:** `192.168.1.161`
* **IP do Telemóvel:** `192.168.1.89` (Pode mudar, verifica nas definições do Wi-Fi do telemóvel).

## 2. Conectar o Telemóvel (ADB via Wi-Fi)
Se o telemóvel não aparecer em `adb devices`, segue estes passos:
1. Liga o telemóvel ao PC via **USB**.
2. No terminal:
   ```bash
   adb tcpip 5555
   ```
3. Desliga o cabo USB.
4. Conecta via IP:
   ```bash
   adb connect 192.168.1.89:5555
   ```
5. Verifica a conexão:
   ```bash
   adb devices
   ```

## 3. Rodar o Backend (Laravel)
O Laravel deve estar configurado para aceitar conexões externas (`0.0.0.0`):
```bash
cd backend
php artisan serve --host=0.0.0.0 --port=8000
```

## 4. Firewall (Importante)
Se a app não carregar dados, o Windows pode estar a bloquear a porta 8000. 
Executa este comando no PowerShell como **Administrador**:
```powershell
New-NetFirewallRule -DisplayName "Laravel Dev Server" -Direction Inbound -LocalPort 8000 -Protocol TCP -Action Allow
```

## 5. Rodar a Aplicação Flutter
Usa o comando abaixo para passar o endereço do backend corretamente:
```bash
cd customer/quick-master
flutter run -d 192.168.1.89:5555 --dart-define=BASE_URL=http://192.168.1.161:8000
```

---
### Notas Extras
* **Cleartext Traffic:** O ficheiro `AndroidManifest.xml` já foi atualizado para permitir conexões `http`.
* **Dica:** Se o Wi-Fi estiver instável e a conexão com o servidor falhar, podes tentar o comando `adb reverse tcp:8000 tcp:8000` e rodar a app apontando para `http://127.0.0.1:8000`.
