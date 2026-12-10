// Menghapus akun pengelola (login + profil). Khusus Admin Utama.
import { handle, HttpError, json, requireAdminUtama, serviceClient } from "../_shared/admin.ts";

Deno.serve(handle(async (req) => {
  const admin = serviceClient();
  const callerId = await requireAdminUtama(req, admin);

  const body = await req.json().catch(() => ({}));
  const id = String(body.id ?? "");
  if (!/^[0-9a-f-]{36}$/i.test(id)) throw new HttpError(400, "Id pengelola tidak valid.");
  if (id === callerId) throw new HttpError(400, "Anda tidak bisa menghapus akun yang sedang dipakai.");

  const { data: target } = await admin.from("pengelola").select("peran").eq("id", id).maybeSingle();
  if (!target) throw new HttpError(404, "Pengelola tidak ditemukan.");

  if (target.peran === "utama") {
    const { count } = await admin
      .from("pengelola")
      .select("id", { count: "exact", head: true })
      .eq("peran", "utama");
    if ((count ?? 0) <= 1) throw new HttpError(400, "Harus tersisa minimal satu Admin Utama.");
  }

  // Hapus foto profil di storage.
  const { data: files } = await admin.storage.from("avatars").list(id);
  if (files?.length) {
    await admin.storage.from("avatars").remove(files.map((f) => `${id}/${f.name}`));
  }

  // Menghapus auth user juga menghapus baris pengelola (on delete cascade).
  const { error } = await admin.auth.admin.deleteUser(id);
  if (error) throw new HttpError(400, `Akun gagal dihapus: ${error.message}`);

  return json({ ok: true });
}));
