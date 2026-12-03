// Replace these placeholders only in a local or deployment config.
// Never use a Supabase service-role or secret key in this file.
window.GRAPHIYY_SUPABASE_URL = "https://bspnywwkktzdiascizeh.supabase.co";
window.GRAPHIYY_SUPABASE_ANON_KEY = "sb_publishable_zX6vRtJ5ogyxjj83PFHxBA_4yrwvjyb";

window.graphiyySupabase = null;

if (
  window.supabase &&
  window.GRAPHIYY_SUPABASE_URL.startsWith("https://") &&
  window.GRAPHIYY_SUPABASE_ANON_KEY &&
  !window.GRAPHIYY_SUPABASE_ANON_KEY.startsWith("YOUR_")
) {
  window.graphiyySupabase = window.supabase.createClient(
    window.GRAPHIYY_SUPABASE_URL,
    window.GRAPHIYY_SUPABASE_ANON_KEY
  );
}
