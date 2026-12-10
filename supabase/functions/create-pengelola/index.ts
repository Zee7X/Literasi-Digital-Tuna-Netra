// Membuat akun pengelola baru tanpa mengganti sesi Admin Utama yang sedang
// login (masalah di versi Firebase lama saat memakai createUserWithEmailAndPassword).
import { handle, HttpError, json, requireAdminUtama, serviceClient } from "../_shared/admin.ts";

const PERAN = ["utama", "operator", "kontributor"];
const GENDER = ["lakiLaki", "perempuan"];

Deno.serve(handle(async (req) => {
  const admin = serviceClient();
  await requireAdminUtama(req, admin);

  const body = await req.json().catch(() => ({}));
  const nama = String(body.nama ?? "").trim();
  const email = String(body.email ?? "").trim().toLowerCase();
  const password = String(body.password ?? "");
  const noHp = String(body.no_hp ?? "").trim();
  const peran = String(body.peran ?? "kontributor");
  const jenisKelamin = body.jenis_kelamin ? String(body.jenis_kelamin) : null;

  if (!nama || nama.length > 120) throw new HttpError(400, "Nama lengkap wajib diisi.");
  if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) throw new HttpError(400, "Format surel belum benar.");
  if (password.length < 8) throw new HttpError(400, "Kata sandi minimal 8 karakter.");
  if (!PERAN.includes(peran)) throw new HttpError(400, "Peran tidak dikenal.");
  if (jenisKelamin && !GENDER.includes(jenisKelamin)) throw new HttpError(400, "Jenis kelamin tidak dikenal.");

  const { data: created, error: createError } = await admin.auth.admin.createUser({
    email,
    password,
    email_confirm: true,
    user_metadata: { nama },
  });
  if (createError || !created.user) {
    const exists = createError?.message?.toLowerCase().includes("already");
    throw new HttpError(exists ? 409 : 400, exists
      ? "Surel ini sudah terdaftar."
      : `Akun gagal dibuat: ${createError?.message ?? "tidak diketahui"}`);
  }

  const { data: row, error: insertError } = await admin
    .from("pengelola")
    .insert({
      id: created.user.id,
      nama,
      email,
      peran,
      no_hp: noHp || null,
      jenis_kelamin: jenisKelamin,
    })
    .select()
    .single();

  if (insertError) {
    // Jangan tinggalkan akun login tanpa profil pengelola.
    await admin.auth.admin.deleteUser(created.user.id);
    throw new HttpError(400, `Profil pengelola gagal disimpan: ${insertError.message}`);
  }

  return json({ pengelola: row }, 201);
}));
