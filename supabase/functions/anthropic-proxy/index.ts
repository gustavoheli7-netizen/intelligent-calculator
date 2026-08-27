import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS"
};

const rateWindowMs = 60_000;
const maxRequestsPerWindow = 20;
const attempts = new Map<string, { count: number; resetAt: number }>();

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "content-type": "application/json" }
  });
}

function checkRateLimit(key: string) {
  const now = Date.now();
  const current = attempts.get(key);
  if (!current || current.resetAt < now) {
    attempts.set(key, { count: 1, resetAt: now + rateWindowMs });
    return true;
  }
  current.count += 1;
  return current.count <= maxRequestsPerWindow;
}

function validarBody(body: any) {
  if (!body || typeof body !== "object") throw new Error("Corpo inválido.");
  if (!Array.isArray(body.messages)) throw new Error("Campo messages é obrigatório.");
  if (body.messages.length > 4) throw new Error("Muitas mensagens na requisição.");
  if (body.max_tokens && Number(body.max_tokens) > 2500) throw new Error("max_tokens acima do limite permitido.");
  return {
    model: body.model || "claude-sonnet-5",
    max_tokens: body.max_tokens || 2000,
    system: body.system,
    messages: body.messages
  };
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return jsonResponse({ error: "Método não permitido." }, 405);

  const anthropicKey = Deno.env.get("ANTHROPIC_API_KEY");
  if (!anthropicKey) return jsonResponse({ error: "ANTHROPIC_API_KEY não configurada no servidor." }, 500);

  const authHeader = req.headers.get("Authorization") || "";
  const supabaseUrl = Deno.env.get("SUPABASE_URL") || "";
  const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") || "";
  const supabase = createClient(supabaseUrl, supabaseAnonKey, {
    global: { headers: { Authorization: authHeader } }
  });

  const { data: userData, error: userError } = await supabase.auth.getUser();
  if (userError || !userData.user) return jsonResponse({ error: "Faça login para usar a leitura de fichas." }, 401);

  const { data: isAdmin, error: adminError } = await supabase.rpc("is_app_admin");
  if (adminError) return jsonResponse({ error: "Não foi possível verificar permissões." }, 500);
  if (!isAdmin) return jsonResponse({ error: "Apenas administradores podem usar a leitura de fichas." }, 403);

  const rateKey = userData.user.id;
  if (!checkRateLimit(rateKey)) return jsonResponse({ error: "Muitas leituras seguidas. Aguarde um minuto." }, 429);

  const dailyLimit = Number(Deno.env.get("ANTHROPIC_DAILY_LIMIT")) || 50;
  const dataReferencia = new Date().toISOString().slice(0, 10);
  const { data: uso, error: usoError } = await supabase.rpc("registrar_uso_anthropic", {
    p_data_referencia: dataReferencia
  });
  if (usoError) return jsonResponse({ error: "Não foi possível registrar o uso diário." }, 500);
  if (uso && uso.contagem > dailyLimit) {
    return jsonResponse({ error: `Limite diário de leituras atingido (${dailyLimit}/dia). Tente novamente amanhã.` }, 429);
  }

  let payload;
  try {
    payload = validarBody(await req.json());
  } catch (error) {
    return jsonResponse({ error: error instanceof Error ? error.message : "Requisição inválida." }, 400);
  }

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 45_000);

  try {
    const resp = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        "x-api-key": anthropicKey,
        "anthropic-version": "2023-06-01"
      },
      body: JSON.stringify(payload),
      signal: controller.signal
    });

    const data = await resp.json().catch(() => ({}));
    if (!resp.ok) {
      const message = data?.error?.message || `Erro ${resp.status} na API da Anthropic.`;
      return jsonResponse({ error: message, status: resp.status }, resp.status);
    }
    return jsonResponse(data);
  } catch (error) {
    const message = error instanceof DOMException && error.name === "AbortError"
      ? "Tempo limite excedido ao chamar a Anthropic."
      : "Falha ao chamar a Anthropic.";
    return jsonResponse({ error: message }, 502);
  } finally {
    clearTimeout(timeout);
  }
});
