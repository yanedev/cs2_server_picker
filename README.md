# CS2 Server Picker

A simple PowerShell script that blocks Valve server clusters via Windows Firewall, allowing you to filter CS2 matchmaking by region. No game files are modified. All firewall rules are automatically removed when the script exits.

## Pokretanje

1. Prebaci fajl `cs2-server-picker.ps1` na Windows
2. Desni klik → **Run with PowerShell as Administrator** (mora admin jer diramo firewall)
3. Izaberi servere koje hoćeš da blokiraš (npr. `4,5` za Turkey + Russia)
4. Igraj CS2 - matchmaking će izbegavati blokirane servere
5. Kad završiš, pritisni **Enter** i skripta briše sva pravila

## Kako radi

- Dodaje **outbound firewall pravila** koja blokiraju IP rangove Valve servera za odabrane regione
- Kad pritisneš Enter (ili zatvoriš prozor / Ctrl+C), automatski briše sva pravila sa prefiksom `CS2-ServerPicker`
- Ne dira nijedan game fajl, ne menja ništa trajno

## Napomena

IP rangovi su bazirani na community listama i mogu se promeniti kad Valve doda/pomeri servere. Ako primetiš da i dalje dobacuješ na turske servere, možda treba ažurirati IP opsege. Možeš proveriti aktuelne rangove na sajtovima kao što je **steamcn** ili **Valve server list** communities.

Za tvoj slučaj - ukucaj **4** (Turkey) kad te pita, i to bi trebalo da reši problem.
