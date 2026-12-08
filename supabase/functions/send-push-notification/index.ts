import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

type NotificationRecord = {
  id: string;
  user_id: string;
  type: string;
  title: string;
  body: string;
  related_post_id?: string | null;
  related_user_id?: string | null;
};

type PushSubscription = {
  id: string;
  device_token: string;
};

type ServiceAccount = {
  client_email: string;
  private_key: string;
  project_id?: string;
};

const fcmScope = "https://www.googleapis.com/auth/firebase.messaging";
const tokenUrl = "https://oauth2.googleapis.com/token";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type, x-raregister-push-secret",
};

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (request.method !== "POST") {
    return json({ error: "Use POST." }, 405);
  }

  const webhookSecret = Deno.env.get("PUSH_WEBHOOK_SECRET");
  if (
    webhookSecret &&
    request.headers.get("x-raregister-push-secret") !== webhookSecret
  ) {
    return json({ error: "Unauthorized." }, 401);
  }

  const payload = await request.json().catch(() => null);
  const record = (payload?.record ?? payload) as NotificationRecord | null;
  const providedSubscriptions = Array.isArray(payload?.subscriptions)
    ? (payload.subscriptions as PushSubscription[])
    : null;
  if (!record?.id || !record.user_id || !record.title || !record.body) {
    return json({ error: "Invalid notification payload." }, 400);
  }

  const supabaseUrl = requireEnv("SUPABASE_URL");
  const projectId = requireEnv("FIREBASE_PROJECT_ID");
  const serviceAccount = readServiceAccount();
  const accessToken = await getAccessToken(serviceAccount);

  let supabase: ReturnType<typeof createClient> | null = null;
  let activeSubscriptions = (providedSubscriptions ?? [])
    .filter((subscription) => subscription.id && subscription.device_token);

  if (activeSubscriptions.length === 0) {
    const adminKey = readSupabaseAdminKey();
    if (adminKey) {
      supabase = createClient(supabaseUrl, adminKey, {
        auth: { persistSession: false },
      });

      const { data: subscriptions, error } = await supabase
        .from("push_subscriptions")
        .select("id, device_token")
        .eq("user_id", record.user_id)
        .eq("enabled", true);

      if (error) {
        return json({ error: error.message }, 500);
      }

      activeSubscriptions = (subscriptions ?? []) as PushSubscription[];
    }
  }

  if (activeSubscriptions.length === 0) {
    return json({ delivered: 0, skipped: "No active devices." });
  }

  const results = await Promise.allSettled(
    activeSubscriptions.map((subscription) =>
      sendFcmMessage({
        accessToken,
        projectId,
        token: subscription.device_token,
        notification: record,
      })
    ),
  );

  if (supabase) {
    await disableInvalidTokens({
      supabase,
      subscriptions: activeSubscriptions,
      results,
    });
  }

  return json({
    delivered: results.filter((result) => result.status === "fulfilled").length,
    failed: results.filter((result) => result.status === "rejected").length,
  });
});

async function sendFcmMessage({
  accessToken,
  projectId,
  token,
  notification,
}: {
  accessToken: string;
  projectId: string;
  token: string;
  notification: NotificationRecord;
}) {
  const route = routeFor(notification);
  const response = await fetch(
    `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
    {
      method: "POST",
      headers: {
        Authorization: `Bearer ${accessToken}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        message: {
          token,
          notification: {
            title: notification.title,
            body: notification.body,
          },
          data: {
            notification_id: notification.id,
            type: notification.type,
            route,
            post_id: notification.related_post_id ?? "",
            user_id: notification.related_user_id ?? "",
          },
          android: {
            priority: "HIGH",
            notification: {
              channel_id: "raregister_social",
              click_action: "FLUTTER_NOTIFICATION_CLICK",
            },
          },
          apns: {
            payload: {
              aps: {
                sound: "default",
              },
            },
          },
        },
      }),
    },
  );

  if (!response.ok) {
    const body = await response.text();
    throw new Error(body);
  }
}

async function disableInvalidTokens({
  supabase,
  subscriptions,
  results,
}: {
  supabase: ReturnType<typeof createClient>;
  subscriptions: PushSubscription[];
  results: PromiseSettledResult<void>[];
}) {
  const invalidIds = results.flatMap((result, index) => {
    if (result.status === "fulfilled") return [];
    const message = result.reason instanceof Error ? result.reason.message : "";
    return message.includes("UNREGISTERED") ||
      message.includes("registration-token-not-registered")
      ? [subscriptions[index].id]
      : [];
  });

  if (invalidIds.length === 0) return;

  await supabase
    .from("push_subscriptions")
    .update({ enabled: false })
    .in("id", invalidIds);
}

function routeFor(notification: NotificationRecord) {
  if (notification.related_post_id) return `/posts/${notification.related_post_id}`;
  if (notification.related_user_id) return `/u/${notification.related_user_id}`;
  return "/notifications";
}

async function getAccessToken(serviceAccount: ServiceAccount) {
  const now = Math.floor(Date.now() / 1000);
  const header = { alg: "RS256", typ: "JWT" };
  const claimSet = {
    iss: serviceAccount.client_email,
    scope: fcmScope,
    aud: tokenUrl,
    exp: now + 3600,
    iat: now,
  };

  const unsignedToken = `${base64Url(JSON.stringify(header))}.${
    base64Url(JSON.stringify(claimSet))
  }`;
  const key = await importPrivateKey(serviceAccount.private_key);
  const signature = await crypto.subtle.sign(
    "RSASSA-PKCS1-v1_5",
    key,
    new TextEncoder().encode(unsignedToken),
  );
  const jwt = `${unsignedToken}.${base64Url(new Uint8Array(signature))}`;

  const response = await fetch(tokenUrl, {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });

  const data = await response.json();
  if (!response.ok) {
    throw new Error(data.error_description ?? "Could not get FCM access token.");
  }
  return data.access_token as string;
}

async function importPrivateKey(privateKey: string) {
  const normalizedKey = privateKey.replaceAll("\\n", "\n");
  const base64 = normalizedKey
    .replace("-----BEGIN PRIVATE KEY-----", "")
    .replace("-----END PRIVATE KEY-----", "")
    .replace(/\s/g, "");
  const binary = Uint8Array.from(atob(base64), (char) => char.charCodeAt(0));

  return crypto.subtle.importKey(
    "pkcs8",
    binary.buffer,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
}

function readServiceAccount(): ServiceAccount {
  const raw = Deno.env.get("FCM_SERVICE_ACCOUNT_JSON");
  if (raw) return JSON.parse(raw) as ServiceAccount;

  return {
    client_email: requireEnv("FCM_CLIENT_EMAIL"),
    private_key: requireEnv("FCM_PRIVATE_KEY"),
    project_id: Deno.env.get("FIREBASE_PROJECT_ID") ?? undefined,
  };
}

function readSupabaseAdminKey() {
  const appSecretKey = Deno.env.get("RAREGISTER_SUPABASE_SECRET_KEY");
  if (appSecretKey) return appSecretKey;

  const legacyServiceRole = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (legacyServiceRole) return legacyServiceRole;

  const secretKey = Deno.env.get("SUPABASE_SECRET_KEY");
  if (secretKey) return secretKey;

  const secretKeys = Deno.env.get("SUPABASE_SECRET_KEYS");
  if (secretKeys) {
    const parsed = JSON.parse(secretKeys) as Record<string, string>;
    const defaultKey = parsed.default ?? Object.values(parsed)[0];
    if (defaultKey) return defaultKey;
  }

  return null;
}

function requireEnv(name: string) {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`Missing ${name}.`);
  return value;
}

function base64Url(value: string | Uint8Array) {
  const bytes = typeof value === "string" ? new TextEncoder().encode(value) : value;
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "");
}

function json(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}
