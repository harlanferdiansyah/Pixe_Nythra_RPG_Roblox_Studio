# PIXE NYTHRA — SUMMON SAGA (Roblox MVP)
## Design Document & Rencana Pembuatan Teknis

> Versi: 1.0 (MVP)  |  Tipe: Gacha Summon + Auto-Battler RPG  |  Target: PC + Mobile (Roblox Studio / Rojo)

---

## 1. Ringkasan Eksekutif

Game ini adalah **idle/gacha auto-battler** bergaya "Pixel Summon Saga":
pemain melakukan **summon** untuk mengumpulkan hero dengan rarity acak, menyusun
**tim berisi 4 hero**, lalu **bertarung otomatis** melawan gelombang monster demi
mendapatkan Gold, Gems, dan EXP. Hasil pertempuran menentukan berapa jauh pemain
bisa maju di **Wave progression**. Semua data tersimpan lewat **DataStore**.

MVP ini adalah fondasi lengkap yang bisa langsung dipublikasikan lalu dikembangkan
lebih lanjut (skill, item, story mode, PvP, dll).

---

## 2. Referensi

- Referensi utama: *Pixel Summon Saga* (Roblox) — gacha gacha + tim hero + wave combat.
- Semua nama, inisial, angka keseimbangan, dan kode di proyek ini **ASLI buatan sendiri**
  agar aman dari klaim copyright/plagiarisme.

---

## 3. Core Loop Game

```
        ┌──────────────────────────────────────────────┐
        │                                              │
        ▼                                              │
  1. SUMMON (Gold/Gems) ──► 2. Koleksi Hero            │
        │                      (rarity, dupe, jual)    │
        ▼                                              │
  4. Upload ke Wave berikutnya ──► 3. Susun TIM 4 hero ─┘
        ▲                                              │
        └── 5. AUTO-BATTLE gelombang (menang: Gold+EXP)
                                  (kalah: ulangi wave)
```

- **Sumber daya:** Gold (utama, dari battle + jual hero), Gems (premium, dari boss).
- **Progresi:** Wave naik → musuh makin kuat → hadiah makin besar → hero level up.
- **Loop sosial:** duplikat hero dijual → gold → summon lagi.

---

## 4. Fitur MVP (Scope Lengkap)

| Area | Fitur |
|------|-------|
| Summon/Gacha | Roll 1x & 10x, odds rarity ber-GPU, Pity Epic & Legend, animasi reveal kartu, simpan koleksi hero ke DataStore |
| Tim | 4 slot tim, pasang/lepas hero, konfirmasi di GUI |
| Auto-Battle | Arena 3D, gelombang monster + boss tiap 5 wave, serangan otomatis (projectile), HP bar, damage number, crit, heal support |
| Progresi | EXP & level hero (stat naik), wave scaling, leaderstats Gold/Gems/Wave/Wins via HUD |
| Dunia | Hub voxel: altar summon, gerbang arena, platform tim |

---

## 5. Sistem Summon / Gacha

### 5.1 Odds Rarity (weight = 100)
| Rarity | Weight | Peluang | Warna UI | Jual |
|--------|-------:|--------:|----------|-----:|
| Common | 50 | 50% | Abu-abu | 40 |
| Rare | 28 | 28% | Biru | 120 |
| Epic | 14 | 14% | Ungu | 350 |
| Legendary | 6 | 6% | Emas | 900 |
| Mythic | 2 | 2% | Merah-pink | 2500 |

### 5.2 Biaya
- Summon 1x = **150 Gold** (atau 60 Gems)
- Summon 10x = **1350 Gold** (diskon, atau 540 Gems)
- Gold awal pemain baru = **750** (bisa 5x summon) + 1 hero starter gratis.

### 5.3 Pity System (anti sial)
- **Pity Epic:** tiap 10 summon tanpa Epic+ → jamin Epic/lebih di summon ke-10.
- **Pity Legend:** tiap 40 summon tanpa Legendary+ → jamin Legendary/Mythic.
- Pity dihitung per pemain dan **disimpan** ke DataStore (tidak hilang saat keluar).

### 5.4 Hero Pool
12 definisi hero, 5 rarity, 6 role (Tank, Ranger, Mage, Assassin, Support, Overlord).
Setiap hero: `BasePower`, `BaseHP`, `AttackInterval`, warna, role.
Stat naik per level: **+3 Power, +15 HP max** per level.

### 5.5 Animasi Reveal
Overlay layar penuh saat summon sukses:
- 1x → kartu besar di tengah; 10x → grid kartu.
- Kartu masuk dengan animasi scale (Back ease), border warna rarity, nama + rarity + role.
- Tombol SKIP mempercepat, tombol TUTUP menutup reveal.

---

## 6. Sistem Hero & Tim

- Hero disimpan sebagai entri ber-**Uid unik** (GUID) di profil pemain.
- Field hero: `Uid, Id, Name, Rarity, Level, Exp`.
- Stat (Power/MaxHP) **tidak disimpan** — selalu **dihitung ulang** dari definisi
  + level (`Base + LevelBonus`). Ini mencegah data korup/curang stat.
- **Tim = 4 slot** berisi Uid hero. Hero otomatis masuk tim saat baru didapat
  sampai slot penuh. Pemain bebas pasang/lepas dari GUI.
- Duplikat bisa **dijual** jadi Gold (lihat tabel harga di 5.1).

---

## 7. Sistem Auto-Battle

### 7.1 Alur
1. Pemain menekan **FIGHT WAVE** (wave saat ini) atau **BOSS CHALLENGE**.
2. Server membuat arena per pemain di Workspace: tim hero di sisi selatan,
   musuh di sisi utara (posisi di-offset per pemain supaya beberapa pemain
   bisa bertarung bersamaan tanpa bentrok).
3. Server menjalankan **simulasi otomatis** (tick 0.2 dtk):
   - Tiap unit menyerang setelah `AttackInterval`-nya habis.
   - Serangan ditampilkan sebagai **projectile 3D** yang meluncur ke target.
   - Damage ditampilkan sebagai angka melayang (crit = kuning + teks CRIT).
   - HP bar BillboardGUI di atas unit diperbarui.
4. Semua musuh mati → **VICTORY**; semua hero mati → **DEFEAT**.

### 7.2 Rumus Damage
```
dmg   = floor(Power * (0.9 + random*0.2) * (crit ? 1.8 : 1) * (skill ? SkillMult : 1))
crit  = 12% peluang
skill = setiap N serangan (default 4), damage x1.6 + gelombang AOE visual
target = unit lawan dengan HP terendah yang masih hidup
```
Support hero setiap 3 serangan **menyembuhkan** sekutu HP terendah
sebesar `35% Power`-nya.

### 7.3 Gelombang & Skalasi
- Jumlah musuh tiap wave: `min(2 + floor(wave/2), 6)`.
- Musuh bergiliran dari 4 template (Mossling, Cave Crawler, Ember Golem, Frost Reaper).
- HP musuh  = `BaseHP * (1 + (wave-1)*0.18)`
- Power musuh = `BasePower * (1 + (wave-1)*0.10)`
- **Boss tiap wave kelipatan 5**, atau via BOSS CHALLENGE.
  Boss: HP campur scaling + reward besar + hadiah **Gems**.

### 7.4 Hadiah
- Menang normal: `Gold = Σ Reward musuh + wave*8`; semua hero tim dapat
  `XP = 35 + wave*4`.
- Menang boss: `Gold = Boss.Reward + wave*12` (x3 saat challenge) + `Gems`.
- Kalah: wave **tidak naik**, pemain bisa langsung coba lagi setelah mengatur tim.
- Setiap battle dimulai dengan hero sudah **full HP**.

---

## 8. Progresi & Leveling

- Hero naik level saat EXP sesuai kurva: `XP_needed(L) = 100 + (L-1)*25`.
- Tiap level: `Power +3`, `MaxHP +15`, max level **100**.
- Wave, Gold, Gems, Wins, Losses, jumlah summon & pity tergabung dalam profil
  dan disimpan otomatis.

---

## 9. UI/UX Spesifikasi

Layout desktop (dan responsif untuk layar sempit):
- **Top bar**: judul game, Gold, Gems, Wave, jumlah tim.
- **Tab bawah**: `SUMMON` | `TIM` | `HEROES` | `ARENA`.
- **SUMMON**: daftar odds/warna rarity, bar progress pity, tombol Summon 1x/10x,
  overlay animasi reveal.
- **TIM**: 4 kartu slot + picker seluruh koleksi (klik untuk pasang/lepas).
- **HEROES**: grid koleksi, setiap kartu menampilkan nama, rarity, level, POWER,
  HP, bar EXP, tombol PASANG/LEPAS dan JUAL (dengan konfirmasi 2 klik).
- **ARENA**: info wave, preview musuh, tombol FIGHT WAVE & BOSS CHALLENGE,
  overlay hasil pertarungan (hadiah + level-up).

Semua GUI dibuat lewat LocalScript (`NythraClient.client.lua`) sehingga mudah
diubah dan responsif di ponsel.

---

## 10. Dunia & Map (voxel / procedural)

- Generator `WorldService` membuat hub voxel: plaza, altar *Summon Portal*,
  gerbang *Adventure Gate*, *Nythra Merchant*, jembatan, arena pertarungan,
  penanda boss, dan *Return Portal* — semua memakai part kotak berwarna
  (gaya blok) tanpa aset eksternal.
- Arena tempat BattleService meletakkan unit berada di koordinat yang konsisten
  dengan dunia ini (z = 185).

---

## 11. Persistence (DataStore)

Key per pemain: `"player_" .. UserId` di DataStore `PixeNythra_SummonSaga_v2`.

```json
{
  "Gold": 750, "Gems": 0, "Wave": 1,
  "Wins": 0, "Losses": 0, "Summons": 0,
  "PityEpic": 0, "PityLeg": 0,
  "Heroes": [ { "Uid": "...", "Id": "moss_guard", "Name": "Moss Guard",
                "Rarity": "Common", "Level": 3, "Exp": 40 } ],
  "Team": [ "uid1", "uid2" ]
}
```

- AutoSave tiap 60 detik + save saat `PlayerRemoving` dan `BindToClose`.
- Load selalu **dimigrasi/sanitasi**: angka di-clamp, hero tak dikenal dibuang,
  tim dipangkas ke maks 4, hero hilang dipulihkan.
- Starter hero gratis bila koleksi kosong.

---

## 12. Arsitektur Teknis

### 12.1 Struktur Folder (Rojo)
```
src/
├── ReplicatedStorage/
│   └── Modules/
│       ├── GameConfig.lua        # angka keseimbangan (server+client)
│       ├── GameData.lua          # helper stat/rarity/serialisasi
│       ├── Network.lua           # RemoteFunction terpusat
│       └── ClientUI/
│           ├── UIHelpers.lua     # factory GUI
│           └── RevealUI.lua      # animasi reveal summon
├── ServerScriptService/
│   ├── NythraMain.server.lua     # boot: build dunia, init service, GetState
│   ├── WorldService.lua          # generator dunia voxel
│   ├── DataService.lua           # profil + DataStore + autosave
│   ├── SummonService.lua         # gacha + pity + jual + tim
│   └── BattleService.lua         # auto-battle gelombang (autoritatif server)
└── StarterPlayer/StarterPlayerScripts/
    └── NythraClient.client.lua   # GUI + animasi
```

### 12.2 Konsep *Server Authority*
Semua logika penting (roll gacha, penentuan rarity, hasil battle, reward,
ekonomi) berjalan **hanya di server**. Client hanya meminta via RemoteFunction
dan menampilkan hasil — mencegah pemain curang memodifikasi data lokal.

### 12.3 Remote API
| Remote | Arah | Fungsi |
|--------|------|--------|
| `GetState` | C→S | Ambil profil publik + ringkasan config |
| `Summon` | C→S | Roll 1x / 10x (gold atau gems), kembalikan hero hasil + profil |
| `SellHero` | C→S | Jual hero (konfirmasi client, validasi server) |
| `EquipHero` | C→S | Pasang/lepas hero dari tim |
| `Battle` | C→S | Jalankan auto-battle wave/boss (blocking sampai selesai) |

Semua remote memvalidasi: kepemilikan hero, biaya cukup, tim berisi hero,
tipe argumen benar, dan kunci anti-battle-ganda.

### 12.4 Kinerja & Keamanan
- 1 coroutine per battle; folder battle dihancurkan setelah selesai.
- Posisi arena di-offset per pemain agar battle bersamaan tidak bertabrakan.
- DataStore hanya disentuh saat load/save (bulk, bukan per-event).
- Validasi semua input remote termasuk tipe data & biaya.

---

## 13. Keseimbangan & Rumus (ringkas)

```
HeroAtk  = BasePower + (Level-1)*3
HeroHP   = BaseHP + (Level-1)*15
Dmg      = AttackPower * [0.90..1.10] * (crit?1.8:1)
EnemyHP  = BaseHP * (1 + (wave-1)*0.18)
EnemyPWR = BasePower * (1 + (wave-1)*0.10)
GoldWin  = Σ EnemyReward + wave*8   (boss: BossReward + wave*12, x3 challenge)
GemsBoss = 5 + floor(wave/5)
XP       = (35 + wave*4) per hero per menang
XPneeded = 100 + (level-1)*25
```

---

## 14. Roadmap & Milestone

| Milestone | Isi | Status |
|-----------|-----|--------|
| M0 Design Doc | Dokumen ini | ✅ di proyek ini |
| M1 Gacha | Odds, pity, roll 1x/10x, animasi reveal, koleksi, jual | ✅ di proyek ini |
| M2 Auto-Battle | Arena 3D, wave + boss, projectile, HP bar, crit | ✅ di proyek ini |
| M3 Progresi & GUI | Leveling, HUD tab, responsive mobile | ✅ di proyek ini |
| M4 Persistence | DataStore + autosave + migrasi | ✅ di proyek ini |
| M5 Publikasi | Publish place, set thumbnail/deskripsi, uji ponsel | ⏳ tindakanmu di Studio |
| 1.0 Beta | **✅ Skill & efek dasar (SKILL! x1.6 + gelombang AOE), 17 hero, suara opsional** — lanjut: item/gear, story wave, sound penuh | 🕐 sebagian ✅ di proyek ini |
| 2.0 | PvP/leaderboard, guild, event, gamepass/Robux | 🕐 roadmap panjang |

---

## 15. Checklist Validasi MVP (sebelum publish)

- [ ] Summon 1x & 10x mengurangi gold dengan benar & menambah koleksi.
- [ ] Pity bekerja: uji 10 summon beruntun → ada Epic+.
- [ ] Reveal muncul & bisa di-skip/ditutup.
- [ ] Jual hero menambah gold & dikeluarkan dari tim bila terpasang.
- [ ] Tim max 4; pasang/lepas berfungsi.
- [ ] FIGHT WAVE menghasilkan unit 3D, projectile, damage number, HP bar.
- [ ] Victory naikkan Wave + beri Gold/XP; Defeat tidak menaikkan Wave.
- [ ] Level up menaikkan POWER/HP.
- [ ] Dua pemain bisa battle bersamaan (mulai Start Server).
- [ ] Reload game (keluar-masuk) mempertahankan data via DataStore.
- [ ] UX ponsel: semua tombol terjangkau.

---

## 16. Catatan Hukum & Publishing Akhir

- Jangan salin aset (model/audio/UI/gambar) dari game Roblox lain.
- Desain, kode, dan penulisan game ini asli; gunakan nama & ikon sendiri.
- Publikasi lewat akun/grup sendiri; atur genre, umur, ikon, thumbnail, dan
  kebijakan monetisasi sesuai platform.
- Uji exploit, performa ponsel, dan keamanan DataStore sebelum rilis publik.


