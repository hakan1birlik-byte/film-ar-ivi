# 🎬 Film Arşivim

Kişisel film arşivi: tek dosya HTML + Tailwind CSS + Supabase. Telefon ve bilgisayara tam uyumlu, koyu tema.

## Özellikler
- Film ekleme, düzenleme, silme (ad, tür, 1–10 arası buçuklu puan, izlenme tarihi, notlar)
- Ada göre arama, türe göre filtre, tarihe/puana/ada göre sıralama
- Supabase Auth ile e-posta + şifre girişi; her kullanıcı yalnızca kendi filmlerini görür (RLS)
- Film afişleri otomatik bulunur (Vikipedi; isteğe bağlı TMDB anahtarıyla daha isabetli)
- Platform (Netflix, Prime Video, Disney+, Exxen…), dizilerde kalınan sezon/bölüm ve son izleme zamanı; afişlerin altında küçük etiketler, "İzlemeye devam et" sırası, platform filtreleri
- Detay penceresinde oyuncular: dizideki/filmdeki rol adı ve altında parantez içinde gerçek adı (Wikidata; TMDB anahtarıyla rol adları ve fotoğraflar daha eksiksiz)
- Afişe tıklayıp görseli elle değiştirme: cihazdan yükleme (telefon galerisi dahil), sürükle-bırak, bağlantı yapıştırma, kaldırma
- Netflix izleme geçmişi (NetflixViewingHistory.csv) veya başka bir CSV'den toplu içe aktarma; dizi bölümleri tek kayıtta birleşir
- Trakt'tan güncelle: Trakt'a bağlı Netflix, HBO Max, Prime Video… geçmişi ve dizilerde kalınan bölüm (index.html içinde TRAKT_CLIENT_ID gerekir)
- Buluta aktar: demo modunda bu tarayıcıya eklenen kayıtları giriş yaptıktan sonra Supabase'e taşır
- Yönetim paneli (admin-setup.sql): üye listesi, üyelerin arşivleri (salt okunur), şifre sıfırlama e-postası, paylaşım QR kodu
- İzleyeceklerim: TMDB'den arayıp listeye ekleme, nerede yayında olduğu, tek dokunuşla "İzlemeye başladım"
- Supabase ayarları boşsa **demo modu**: örnek verilerle çalışır, veriler tarayıcıda saklanır

## Kurulum
1. Supabase'de **SQL Editor**'ı açıp `supabase-setup.sql` dosyasını çalıştırın.
2. `index.html` içinde en üstteki iki alanı doldurun (Project Settings → API):
   ```js
   const SUPABASE_URL      = "https://xxxx.supabase.co";
   const SUPABASE_ANON_KEY = "eyJ...";
   ```
3. **Authentication → URL Configuration** bölümünde *Site URL* olarak sitenin adresini (ör. GitHub Pages adresi) girin; onay ve şifre sıfırlama e-postaları buraya yönlendirir.
4. Dosyayı tarayıcıda açın ya da GitHub Pages ile yayınlayın.

> `anon` anahtarı tarayıcıda görünür olacak şekilde tasarlanmıştır; verileri koruyan şey RLS kurallarıdır. `service_role` anahtarını asla bu dosyaya koymayın.
