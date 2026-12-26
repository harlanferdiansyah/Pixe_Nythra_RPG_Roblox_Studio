PIXE NYTHRA — SUMMON SAGA
========================
Roblox project: Gacha Summon + Auto-Battler (MVP)

INSTALL CEKATAN
1. Buka folder PixeNythraRPG.
2. Opsi A (Rojo CLI - otomatis):
   - Install Rojo dari https://rojo.space
   - Klik dua kali build.ps1 (atau `powershell -File build.ps1`)
   - Buka PixeNythraSummonSaga.rbxlx di Studio -> Publish.
   Opsi B (Rojo manual): `rojo build default.project.json --output place.rbxlx`
   Opsi C (MANUAL/copy-paste): buat experience Baseplate lalu:
   - ReplicatedStorage > Folder "Modules": salin isi src/ReplicatedStorage/Modules
   - ServerScriptService: salin semua file src/ServerScriptService
   - StarterPlayer > StarterPlayerScripts: salin NythraClient.client.lua
3. PUBLISH experience-nya dulu (DataStore tidak aktif di tempat yang belum publish).
4. Game Settings > Security > aktifkan "Enable Studio Access to API Services"
   hanya jika ingin menguji DataStore dari Studio.
5. Tekan Play, test dengan Start Server + beberapa pemain, dan viewport ponsel.

FITUR BARU (UPDATE TERBARU)
- Hero baru: Bramble Runner, Coral Singer, Quantum Blade, Dawn Hydra, Starlord Nythra.
- Efek SKILL!: hero memicu damage x1.6 + gelombang AOE setiap N serangan
  (atur di GameConfig: Config.SkillEveryDefault / SkillMultDefault).
- Suara opsional: isi Config.Sounds di GameConfig dengan rbxassetid audio
  milikmu (Create > Audio). Kosongkan = senyap (aman).

STRUKTUR FILE
- src/ReplicatedStorage/Modules/GameConfig.lua   -> semua angka keseimbangan & suara
- src/ReplicatedStorage/Modules/GameData.lua     -> helper stat/rarity dipakai server+client
- src/ReplicatedStorage/Modules/Network.lua      -> pembuat RemoteFunction terpusat
- src/ReplicatedStorage/Modules/ClientUI/        -> helper GUI client + animasi reveal
- src/ServerScriptService/NythraMain.server.lua  -> boot server
- src/ServerScriptService/WorldService.lua       -> membangun dunia voxel (hub + arena)
- src/ServerScriptService/DataService.lua        -> profil + DataStore + autosave
- src/ServerScriptService/SummonService.lua      -> gacha, pity, jual hero, tim
- src/ServerScriptService/BattleService.lua      -> auto-battle gelombang 3D + skill
- src/StarterPlayer/StarterPlayerScripts/NythraClient.client.lua -> GUI + efek


CATATAN DATASTORE
- DataStore aktif hanya setelah experience dipublish.
- AutoSave tiap 60 detik + save saat pemain keluar/close.
- Ada starter hero gratis untuk pemain baru.

CATATAN KEASLIAN & RILIS
- Semua nama/kode/desain asli buatan sendiri; jangan salin aset game lain.
- Set ikon, thumbnail, deskripsi, dan pengaturan monetisasi di halaman Create.
- Ujicoba exploit/mobile/performa sebelum publikasi publik.
- Lihat DESIGN_DOC_ID.md untuk desain lengkap & roadmap.
