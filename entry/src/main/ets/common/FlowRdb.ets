import { Context } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';
import { FlowDayRecord, SNAPSHOT_KEY } from './FlowTypes';

const DB_NAME: string = 'FlowDayMain.db';
const TABLE_KV: string = 'flowday_kv';
const TABLE_DAY: string = 'flowday_day';
const DAY_BATCH_SIZE: number = 32;
const DB_VERSION: number = 1;

export class FlowRdb {
  static async open(context: Context): Promise<relationalStore.RdbStore> {
    const config: relationalStore.StoreConfig = {
      name: DB_NAME,
      securityLevel: relationalStore.SecurityLevel.S1
    };
    const store = await relationalStore.getRdbStore(context, config);
    await FlowRdb.migrateSchema(store);
    return store;
  }

  private static async migrateSchema(store: relationalStore.RdbStore): Promise<void> {
    await store.executeSql(
      `CREATE TABLE IF NOT EXISTS ${TABLE_KV} (k TEXT PRIMARY KEY NOT NULL, v TEXT NOT NULL)`
    );
    await store.executeSql(
      `CREATE TABLE IF NOT EXISTS ${TABLE_DAY} (date_key TEXT PRIMARY KEY NOT NULL, snapshot_json TEXT NOT NULL)`
    );
    try {
      await store.executeSql(
        `CREATE INDEX IF NOT EXISTS idx_flowday_day_date ON ${TABLE_DAY}(date_key)`
      );
    } catch (_e) {
    }
  }

  static async readSnapshot(store: relationalStore.RdbStore): Promise<string | undefined> {
    const predicates = new relationalStore.RdbPredicates(TABLE_KV);
    predicates.equalTo('k', SNAPSHOT_KEY);
    const rs = await store.query(predicates, ['v']);
    try {
      if (!rs.goToFirstRow()) {
        return undefined;
      }
      const idx = rs.getColumnIndex('v');
      return rs.getString(idx);
    } finally {
      rs.close();
    }
  }

  static async writeSnapshot(store: relationalStore.RdbStore, json: string): Promise<void> {
    const predicates = new relationalStore.RdbPredicates(TABLE_KV);
    predicates.equalTo('k', SNAPSHOT_KEY);
    const patch: relationalStore.ValuesBucket = {};
    patch['v'] = json;
    const updated = await store.update(patch, predicates);
    if (updated === 0) {
      const row: relationalStore.ValuesBucket = {};
      row['k'] = SNAPSHOT_KEY;
      row['v'] = json;
      await store.insert(TABLE_KV, row);
    }
  }

  /** 按日期规范化存储：与整包 KV 双写，便于日后按日查询或增量同步 */
  static async syncDayRecords(store: relationalStore.RdbStore, records: FlowDayRecord[]): Promise<void> {
    for (let start = 0; start < records.length; start += DAY_BATCH_SIZE) {
      const placeholders: string[] = [];
      const args: string[] = [];
      const end: number = Math.min(start + DAY_BATCH_SIZE, records.length);
      for (let i = start; i < end; i++) {
        const rec: FlowDayRecord = records[i];
        placeholders.push('(?, ?)');
        args.push(rec.dateKey, JSON.stringify(rec));
      }
      await store.executeSql(
        `INSERT OR REPLACE INTO ${TABLE_DAY} (date_key, snapshot_json) VALUES ${placeholders.join(',')}`,
        args
      );
    }
  }

  /**
   * 删除按日表中不在当前 records 内的日期行，避免导入/清空后遗留旧 key，
   * 在 KV 损坏而走 readDayRecords 重建时混入过期数据。
   */
  static async pruneDayRecordsExcept(store: relationalStore.RdbStore, keepDateKeys: string[]): Promise<void> {
    if (keepDateKeys.length === 0) {
      await store.executeSql(`DELETE FROM ${TABLE_DAY}`);
      return;
    }
    const placeholders: string[] = [];
    for (let i = 0; i < keepDateKeys.length; i++) {
      placeholders.push('?');
    }
    const sql =
      `DELETE FROM ${TABLE_DAY} WHERE date_key NOT IN (${placeholders.join(',')})`;
    await store.executeSql(sql, keepDateKeys);
  }

  /** KV 损坏或清空时，尝试从按日表拼回仓库（全局设置使用默认值） */
  static async readDayRecords(store: relationalStore.RdbStore): Promise<FlowDayRecord[] | undefined> {
    const predicates = new relationalStore.RdbPredicates(TABLE_DAY);
    const rs = await store.query(predicates, ['snapshot_json']);
    const out: FlowDayRecord[] = [];
    try {
      if (!rs.goToFirstRow()) {
        return undefined;
      }
      do {
        const idx = rs.getColumnIndex('snapshot_json');
        const js = rs.getString(idx);
        const rec = JSON.parse(js) as FlowDayRecord;
        if (rec.dateKey !== undefined && rec.dateKey.length > 0 && rec.snapshot !== undefined) {
          out.push(rec);
        }
      } while (rs.goToNextRow());
    } finally {
      rs.close();
    }
    return out.length > 0 ? out : undefined;
  }
}
