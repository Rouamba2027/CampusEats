export function sendSuccess(res, { status = 200, message = 'OK', data = undefined }) {
  const payload = { success: true, message };
  if (data !== undefined) payload.data = data;
  return res.status(status).json(payload);
}
