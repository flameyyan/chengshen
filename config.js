// 成神之路 · 云同步配置
// 在 Supabase 后台 Project Settings → API Keys 里找到下面两个值，填进引号里。
// 这两个值本来就是给网页公开使用的，可以放心提交到 GitHub；
// 数据安全由数据库里的行级权限（schema.sql 里的 policy）保证：每个人只能读写自己的事项。
// 两个值都留空时，页面会以“本地模式”运行，数据只存在当前浏览器。
window.PLANNER_CONFIG = {
  supabaseUrl: 'https://pxjkewtjmyurizfstovr.supabase.co',   // 例如 https://abcdefghijkl.supabase.co
  supabaseKey: 'sb_publishable_vIj4ilzyk20xruZYtpF7Gg_BRIAA9Bs',   // Publishable key（sb_publishable_ 开头），或旧版的 anon public key
};
