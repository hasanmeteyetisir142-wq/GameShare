import "jsr:@supabase/functions-js/edge-runtime.d.ts";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
  if (!supabaseUrl || !serviceKey) return json({ error: "Sunucu ayarları eksik." }, 503);

  let body: any;
  try { body = await req.json(); } catch { return json({ error: "Geçersiz JSON" }, 400); }

  const auth = req.headers.get("authorization") ?? "";
  const accessToken = auth.startsWith("Bearer ") ? auth.slice(7) : "";
  if (!accessToken) return json({ error: "Önce yönetici e-postanla giriş yap." }, 401);

  const userResponse = await fetch(supabaseUrl + "/auth/v1/user", {
    headers: { apikey: serviceKey, Authorization: "Bearer " + accessToken },
  });
  if (!userResponse.ok) return json({ error: "Oturum geçersiz veya süresi dolmuş. Tekrar giriş yap." }, 401);
  const user = await userResponse.json();
  if (String(user.email ?? "").toLowerCase() !== "hasanmeteyetisir142@gmail.com") {
    return json({ error: "Bu e-posta adresinin yönetici yetkisi yok." }, 403);
  }

  const headers = { apikey: serviceKey, Authorization: "Bearer " + serviceKey, "Content-Type": "application/json" };
  const base = supabaseUrl + "/rest/v1";

  if (body.action === "list") {
    const r = await fetch(base + "/deletion_requests?select=id,game_id,reason,created_at,status,admin_note,game:games(id,title,author_name,category)&status=eq.pending&order=created_at.desc", { headers });
    const data = await r.json();
    return json(r.ok ? { requests: data } : { error: data.message ?? "Talepler alınamadı." }, r.ok ? 200 : 500);
  }

  if (body.action === "list_code_reviews") {
    const r = await fetch(base + "/game_review_requests?select=id,game_id,reason,details,created_at,status,game:games(id,title,author_name,category,description,game_code,code_check_summary,code_check_issues)&status=eq.pending&order=created_at.asc", { headers });
    const data = await r.json();
    return json(r.ok ? { reviews: data } : { error: data.message ?? "Kod inceleme talepleri alınamadı." }, r.ok ? 200 : 500);
  }

  if (body.action === "decide_code_review" && typeof body.id === "string" && typeof body.game_id === "string") {
    const decision = body.decision === "approve" ? "approved" : body.decision === "reject" ? "rejected" : "";
    if (!decision) return json({ error: "Geçersiz inceleme kararı." }, 400);
    const gameStatus = decision === "approved" ? "published" : "rejected";
    const checkStatus = decision === "approved" ? "warning" : "pending_review";
    const g = await fetch(base + "/games?id=eq." + encodeURIComponent(body.game_id) + "&status=eq.pending_review", {
      method: "PATCH", headers: { ...headers, Prefer: "return=representation" },
      body: JSON.stringify({ status: gameStatus, code_check_status: checkStatus })
    });
    const gameData = await g.json().catch(() => []);
    if (!g.ok || !gameData.length) return json({ error: "İncelemedeki oyun bulunamadı veya güncellenemedi." }, 409);
    const r = await fetch(base + "/game_review_requests?id=eq." + encodeURIComponent(body.id) + "&game_id=eq." + encodeURIComponent(body.game_id) + "&status=eq.pending", {
      method: "PATCH", headers: { ...headers, Prefer: "return=minimal" },
      body: JSON.stringify({ status: decision, admin_note: typeof body.note === "string" ? body.note.slice(0,1000) : null })
    });
    if (!r.ok) return json({ error: "İnceleme talebi güncellenemedi." }, 500);
    return json({ ok: true, status: gameStatus });
  }

  if (body.action === "list_games") {
    const r = await fetch(base + "/games?select=id,title,description,category,author_name,created_at,status,code_check_status,code_check_summary,code_check_issues&status=eq.published&order=created_at.desc", { headers });
    const data = await r.json();
    return json(r.ok ? { games: data } : { error: data.message ?? "Oyunlar alınamadı." }, r.ok ? 200 : 500);
  }

  if (body.action === "clear_code_warning" && typeof body.id === "string") {
    const r = await fetch(base + "/games?id=eq." + encodeURIComponent(body.id) + "&status=eq.published", {
      method: "PATCH",
      headers: { ...headers, Prefer: "return=representation" },
      body: JSON.stringify({ code_check_status: "clean", code_check_summary: null, code_check_issues: [] })
    });
    const data = await r.json().catch(() => []);
    if (!r.ok) return json({ error: "Olası hata uyarısı kaldırılamadı." }, 500);
    if (!data.length) return json({ error: "Yayındaki oyun bulunamadı." }, 404);
    return json({ ok: true, game: data[0] });
  }

  if (body.action === "update_game" && typeof body.id === "string") {
    const allowed = ["title", "description", "category", "author_name", "game_code"];
    const patch: Record<string, string> = {};
    for (const key of allowed) {
      if (Object.prototype.hasOwnProperty.call(body, key)) {
        if (typeof body[key] !== "string") return json({ error: key + " metin olmalı." }, 400);
        patch[key] = body[key].trim();
      }
    }
    if (!Object.keys(patch).length) return json({ error: "Değiştirilecek alan bulunamadı." }, 400);
    if (patch.title !== undefined && (!patch.title || patch.title.length > 80)) return json({ error: "Oyun adı 1-80 karakter olmalı." }, 400);
    if (patch.description !== undefined && patch.description.length > 500) return json({ error: "Açıklama en fazla 500 karakter olabilir." }, 400);
    if (patch.author_name !== undefined && (!patch.author_name || patch.author_name.length > 40)) return json({ error: "Yapımcı adı 1-40 karakter olmalı." }, 400);
    if (patch.category !== undefined && !["Aksiyon", "Bulmaca", "Macera", "Arcade", "Strateji", "Diğer"].includes(patch.category)) return json({ error: "Geçersiz kategori." }, 400);
    if (patch.game_code !== undefined && (!patch.game_code || patch.game_code.length > 200000)) return json({ error: "Oyun kodu boş olamaz ve 200.000 karakteri aşamaz." }, 400);
    const r = await fetch(base + "/games?id=eq." + encodeURIComponent(body.id) + "&status=eq.published", {
      method: "PATCH", headers: { ...headers, Prefer: "return=representation" }, body: JSON.stringify(patch)
    });
    const data = await r.json();
    if (!r.ok) return json({ error: data.message ?? "Oyun güncellenemedi." }, 500);
    if (!data.length) return json({ error: "Oyun bulunamadı." }, 404);
    return json({ ok: true, game: data[0] });
  }

  if (body.action === "delete_game" && typeof body.id === "string") {
    const r = await fetch(base + "/games?id=eq." + encodeURIComponent(body.id) + "&status=eq.published", {
      method: "PATCH", headers: { ...headers, Prefer: "return=minimal" }, body: JSON.stringify({ status: "deleted" })
    });
    if (!r.ok) return json({ error: "Oyun silinemedi." }, 500);
    return json({ ok: true });
  }

  if ((body.action === "approve" || body.action === "reject") && typeof body.id === "string") {
    const status = body.action === "approve" ? "approved" : "rejected";
    if (body.action === "approve") {
      const g = await fetch(base + "/games?id=eq." + encodeURIComponent(body.game_id) + "&status=eq.published", {
        method: "PATCH", headers: { ...headers, Prefer: "return=minimal" }, body: JSON.stringify({ status: "deleted" })
      });
      if (!g.ok) return json({ error: "Oyun silinemedi." }, 500);
    }
    const r = await fetch(base + "/deletion_requests?id=eq." + encodeURIComponent(body.id) + "&status=eq.pending", {
      method: "PATCH", headers: { ...headers, Prefer: "return=minimal" }, body: JSON.stringify({ status })
    });
    if (!r.ok) return json({ error: "Talep güncellenemedi." }, 500);
    return json({ ok: true });
  }
  if (body.action === "grant_base") {
    const creatorName = typeof body.creator_name === "string" ? body.creator_name.trim() : "";
    const amount = body.amount;
    if (!creatorName || creatorName.length > 40) return json({ error: "Geçerli bir yapımcı adı gir." }, 400);
    if (!Number.isSafeInteger(amount) || amount <= 0) return json({ error: "Miktar pozitif ve geçerli bir tam sayı olmalı." }, 400);
    const r = await fetch(base + "/rpc/admin_grant_base", {
      method: "POST", headers,
      body: JSON.stringify({ p_creator_name: creatorName, p_amount: amount })
    });
    const data = await r.json().catch(() => ({}));
    if (!r.ok) return json({ error: data.message ?? "BASE yüklenemedi." }, r.status);
    return json({ ok: true, result: data });
  }
  return json({ error: "Bilinmeyen işlem." }, 400);
});
