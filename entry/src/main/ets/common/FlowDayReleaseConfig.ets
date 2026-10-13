/**
 * 上架发布配置
 *
 * - 隐私政策：将全文放在可访问的 HTTPS 页面，把链接填入 FLOW_DAY_PRIVACY_POLICY_URL；
 *   「设置 → 关于」会在摘要下方显示「查看隐私政策」。留空则不显示外链（页内仍有说明）。
 * - 华为账号：OAuth Client ID 写在 entry/src/main/module.json5 的 metadata.client_id，
 *   须与 AppGallery Connect 配置一致（勿只改此处常量）。
 */
export const FLOW_DAY_PRIVACY_POLICY_URL = '';
