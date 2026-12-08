"""对比两次抓取结果，只为图片变化的行生成 UPDATE（避免重复插入）。"""
import collections
import json
import urllib.parse

v1 = {(r['city_id'], r['name']): r for r in json.load(open('restaurants_v1.json', encoding='utf-8'))}
v2 = {(r['city_id'], r['name']): r for r in json.load(open('restaurants_v2.json', encoding='utf-8'))}

print('v1', len(v1), 'v2', len(v2))
print('v2 图片域名:', collections.Counter(urllib.parse.urlparse(r['image_url']).hostname for r in v2.values()))

changed = [(key, v2[key]['image_url']) for key in v2 if key in v1 and v1[key]['image_url'] != v2[key]['image_url']]
print('需要更新图片的行:', len(changed))
print('v2 相比 v1 缺失:', len([key for key in v1 if key not in v2]))


def esc(text):
    return text.replace('\\', '\\\\').replace("'", "''")


with open('update_images.sql', 'w', encoding='utf-8', newline='\n') as out:
    out.write('SET NAMES utf8mb4;\n')
    for (city_id, name), url in changed:
        out.write(
            "UPDATE restaurant SET image_url='" + esc(url) + "'"
            f" WHERE city_id={city_id} AND name='" + esc(name) + "';\n"
        )
print('written update_images.sql')
