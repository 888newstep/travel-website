"""对比两次抓取，为 cuisine_type / description 变化的行生成 UPDATE。"""
import collections
import json

old = {(r['city_id'], r['name']): r for r in json.load(open('restaurants_v6.json', encoding='utf-8'))}
new = {(r['city_id'], r['name']): r for r in json.load(open('restaurants_v7.json', encoding='utf-8'))}

print('旧', len(old), '新', len(new))
print('新菜系分布:', collections.Counter(r['cuisine_type'] for r in new.values()).most_common(10))

changed = [
    key for key in new
    if key in old and (old[key]['cuisine_type'] != new[key]['cuisine_type'])
]
print('菜系变化的行:', len(changed))
for key in changed[:8]:
    print('  ', new[key]['name'], ':', old[key]['cuisine_type'], '->', new[key]['cuisine_type'])


def esc(text):
    return text.replace('\\', '\\\\').replace("'", "''")


with open('update_cuisine.sql', 'w', encoding='utf-8', newline='\n') as out:
    out.write('SET NAMES utf8mb4;\n')
    for key in changed:
        record = new[key]
        out.write(
            "UPDATE restaurant SET cuisine_type='" + esc(record['cuisine_type'])
            + "', description='" + esc(record['description']) + "'"
            + f" WHERE city_id={record['city_id']} AND name='" + esc(record['name']) + "';\n"
        )
print('written update_cuisine.sql')
