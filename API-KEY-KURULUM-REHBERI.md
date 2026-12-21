# GameShareBase — API anahtarları ve kurulum rehberi

Bu rehber, yedeği başka bir Supabase/Vercel hesabına kurarken hangi anahtarın nereye yazılacağını anlatır.

## 1. Önce yeni Supabase projesini oluştur

1. Supabase Dashboard'da yeni bir proje aç.
2. Project Settings → API (bazı arayüzlerde API Keys) bölümüne gir.
3. Şu iki bilgiyi al:
   - Project URL
   - Publishable key (veya eski arayüzde anon/public key)

Yeni projenin URL ve publishable/anon key değerleri kullanılmalı. Eski projeye ait değerleri yeni kurulumda bırakma.

## 2. Tarayıcıda kullanılan public anahtar

GitHub yedeğindeki `index.html` dosyasını aç. Dosyanın üst tarafında şu iki sabit bulunur:

```js
const SUPABASE_URL="https://YOUR_PROJECT_REF.supabase.co";
const SUPABASE_KEY="YOUR_PUBLISHABLE_OR_ANON_KEY";
```

Bunları yeni projenin değerleriyle değiştir.

**Buraya yalnızca publishable/anon key yazılır.** Bu anahtar tarayıcıya gönderilir ve gizli değildir. Güvenlik, Supabase RLS politikaları ve güvenli RPC/Edge Function kontrolleriyle sağlanmalıdır.

**Asla** `service_role`, `sb_secret_` veya başka bir gizli anahtarı `index.html` içine, GitHub'a ya da istemci tarafındaki JavaScript'e koyma.

## 3. Gemini API anahtarları — Supabase Edge Function Secrets

GameShareBase'in AI oyun düzenleme ve kod kontrolü Gemini kullanır. Gemini anahtarlarını frontend'e değil, yeni Supabase projesinin sunucu tarafı secrets alanına gir.

Supabase Dashboard:
1. Yeni projenin panelini aç.
2. Edge Functions → Secrets bölümüne git (arayüz sürümüne göre Project Settings → Edge Functions → Secrets altında olabilir).
3. Aşağıdaki isimleri tam olarak kullanarak secret ekle:

| Secret adı | Değer |
|---|---|
| `GEMINI_API_KEY` | Gemini API Studio'dan aldığın API anahtarı; AI soru/oyun düzenleme işlevi |
| `GEMINI_CODECHECK_API_KEY` | Kod denetimi için Gemini API anahtarı; aynı anahtarı kullanabilirsin veya ayrı anahtar tanımlayabilirsin |
| `SUPABASE_URL` | Yeni Supabase projesinin Project URL değeri |
| `SUPABASE_SERVICE_ROLE_KEY` | Yeni projenin service_role/secret server key değeri |

Service role anahtarı çok yetkilidir. Sadece Supabase Edge Function Secrets içinde sakla. Sohbete, GitHub'a, Vercel'in frontend değişkenlerine veya `.env.example` dosyasına gerçek değerini yazma.

### Supabase CLI ile ekleme (alternatif)

Supabase CLI yüklü ve giriş yapılmışsa terminalde:

```bash
supabase secrets set \
  SUPABASE_URL="https://YOUR_PROJECT_REF.supabase.co" \
  SUPABASE_SERVICE_ROLE_KEY="YOUR_SERVICE_ROLE_KEY" \
  GEMINI_API_KEY="YOUR_GEMINI_KEY" \
  GEMINI_CODECHECK_API_KEY="YOUR_GEMINI_KEY" \
  --project-ref YOUR_PROJECT_REF
```

Komutu kendi cihazında çalıştır. Gerçek anahtarları komut geçmişi veya ekran görüntülerinde paylaşmamaya dikkat et.

## 4. Edge Function'ları yeni projeye yükle

Yedekteki fonksiyon klasörleri:
- `supabase/functions/gameshare-ai/`
- `supabase/functions/gameshare-codecheck/`
- `supabase/functions/gameshare-admin/`

Önce veritabanı şemasını ve gerekli tabloları yeni projede kur. Sonra secrets değerlerini ayarla ve fonksiyonları dağıt:

```bash
supabase login
supabase link --project-ref YOUR_PROJECT_REF
supabase functions deploy gameshare-ai --no-verify-jwt
supabase functions deploy gameshare-codecheck --no-verify-jwt
supabase functions deploy gameshare-admin --no-verify-jwt
```

Not: Fonksiyonlarda `verify_jwt = false` kullanılması, işlevlerin herkese sınırsız yetki verdiği anlamına gelmemelidir. Fonksiyonların kendi Authorization kontrolleri ve veritabanı RLS/RPC güvenliği korunmalı; yeni projede bunları test et.

## 5. Vercel ayarları

Bu yedek statik HTML uygulamasıdır ve Supabase bağlantı ayarları doğrudan `index.html` içinde tutulur. Mevcut kaynak kodda Vercel'e özel bir frontend API secret gereksinimi tespit edilmedi; Vercel Environment Variables listesi yedek alınırken boş dönmüştü.

Yeni Vercel projesini GitHub yedeğinin branch'ine bağla. Root Directory ve `vercel.json` ayarlarını koru. Vercel'e service_role veya Gemini gizli anahtarlarını ekleme; bunlar Supabase Edge Function Secrets'te kalmalı.

## 6. Kurulum sonrası kontrol listesi

- [ ] `index.html` içindeki Project URL yeni projeye ait.
- [ ] `SUPABASE_KEY` yeni projenin publishable/anon key'i.
- [ ] Dört Supabase secret doğru isimlerle eklendi.
- [ ] Veritabanı tabloları, RLS politikaları, fonksiyonlar ve trigger'lar kuruldu.
- [ ] Üç Edge Function yeni projeye deploy edildi.
- [ ] Kayıt olma ve giriş yapma çalışıyor.
- [ ] Oyun yayınlama ve oynama çalışıyor.
- [ ] BASE cüzdanı, görüntüleme ödülleri ve kopya oyun yönlendirmesi test edildi.
- [ ] AI oyun düzenleme ve kod kontrolü çalışıyor.
- [ ] /admin erişimi ve yönetici işlemleri test edildi.

## Güvenlik notları

- Gerçek gizli anahtarları bu GitHub deposuna commit etme.
- `.env.example` yalnızca örnek isimler içermeli; gerçek değerler içermemeli.
- Bir service_role veya Gemini anahtarı yanlışlıkla herkese açık olduysa sağlayıcı panelinden hemen yenile/iptal et.
- Supabase Auth kullanıcıları, parolaları ve oturumları bu yedeğe dahil değildir.
- Bu rehber mevcut kaynak kodun ihtiyaçlarına göre hazırlanmıştır; yeni projeye geçince yeni Project URL ve key'leri kullan.
