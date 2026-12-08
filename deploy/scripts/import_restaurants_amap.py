#!/usr/bin/env python3
"""用高德 POI 把每城餐厅扩充到 20-30 家。

背景：种子数据每城只有 5-8 家，一按菜系筛就只剩 1 家，看起来像"显示不全"。
这里按城市抓高德「餐饮服务」POI，补齐名称/地址/坐标/评分/人均/营业时间/门店照片。

只采信能被前端正常显示的部分：
  - 必须有评分（没有评分的卡片无法参与"再看评分"筛选）
  - 必须有可代理的照片域名（store.is.autonavi.com / aos-comment.amap.com），
    其它 CDN（aos-cdn-image 等）防盗链且不在前端代理白名单里，宁可用菜系占位图
  - 营业时间统一规范成 `HH:MM-HH:MM,HH:MM-HH:MM`，前端 isOpenNow 才解析得动
  - 菜系取高德 type 的最后一段（如 `餐饮服务;中餐厅;火锅店` → `火锅店`），
    并按菜系轮转取样，避免一屏全是火锅店

用法（在能访问高德的机器上，key 从 travel.env 读，不打印）：
    python3 import_restaurants_amap.py existing.tsv out.sql out.json
existing.tsv 每行 `city_id\tname`，用于排除已有门店。
"""
from __future__ import annotations

import json
import os
import re
import sys
import time
import urllib.parse
import urllib.request

API = 'https://restapi.amap.com/v3/place/text'
ENV_PATH = os.path.expanduser('~/travel/travel.env')

CITY_IDS = {
    '北京': 1, '上海': 2, '广州': 3, '深圳': 4, '成都': 5,
    '西安': 6, '杭州': 7, '重庆': 8, '苏州': 9, '南京': 10,
    '武汉': 11, '长沙': 12, '厦门': 13, '青岛': 14, '昆明': 15,
}

TARGET_PER_CITY = 26      # 加上原有 5-8 家，落在一屏 25-34 家
MIN_RATING = 4.2
USABLE_PHOTO_HOSTS = ('store.is.autonavi.com', 'aos-comment.amap.com')
BRACKET_RE = re.compile(r'[（(].*?[)）]')

# 高德 type 末段经常是「餐饮相关」「中餐厅」这种分类垃圾，直接拿来当口味筛选标签
# 会让用户看到「口味 · 餐饮相关」。这里按关键词归一到一套可读的菜系词表，认不出的
# 落到「其他美食」，保证筛选标签始终是人话。
CUISINE_RULES = [
    ('火锅', ('火锅', '涮肉', '涮羊肉', '串串')),
    ('川菜', ('川菜', '四川', '重庆菜', '冒菜', '麻辣')),
    ('湘菜', ('湘菜', '湖南')),
    ('粤菜', ('粤菜', '广东', '潮汕', '顺德', '茶餐厅')),
    ('淮扬菜', ('淮扬', '扬州')),
    ('苏菜', ('苏菜', '苏州菜', '南京菜', '金陵')),
    ('本帮菜', ('本帮', '上海菜')),
    ('北京菜', ('北京菜', '京菜', '烤鸭')),
    ('鲁菜', ('鲁菜', '山东')),
    ('东北菜', ('东北菜', '东北')),
    ('清真菜', ('清真', '回民')),
    ('西北菜', ('西北菜', '陕西', '西安', '新疆', '兰州')),
    ('云南菜', ('云南', '滇菜')),
    ('湖北菜', ('湖北', '武汉菜', '楚菜')),
    ('福建菜', ('福建', '闽菜', '厦门菜')),
    ('日本料理', ('日本料理', '日式', '寿司', '居酒屋', '拉面')),
    ('韩国料理', ('韩国料理', '韩式', '部队锅', '石锅拌饭')),
    ('西餐', ('西餐', '法式', '意式', '牛排', '披萨', '美式', '西式')),
    ('东南亚菜', ('泰式', '越南', '东南亚', '泰餐')),
    ('烧烤', ('烧烤', '烤串', '烤肉', '炙子烤肉', '串吧')),
    ('海鲜', ('海鲜', '龙虾', '蟹')),
    ('素菜', ('素菜', '素食', '斋菜')),
    ('面食', ('面馆', '拉面', '米粉', '面食', '粉面')),
    ('小吃', ('小吃', '风味小吃', '零点', '快餐', '简餐', '汉堡')),
    ('咖啡甜品', ('咖啡', '甜品', '面包', '蛋糕', '奶茶', '冰激凌')),
]


# 连锁品牌直接定菜系：高德给它们的 type 往往只是「快餐厅」，标签里又混着招牌菜、
# 促销词，靠关键词会判出「必胜客 → 韩国料理」这种结果。品牌是最确定的信号，先判。
BRAND_RULES = [
    ('西餐', ('必胜客', '达美乐', '棒约翰', '汉堡王', '麦当劳', '肯德基', '萨莉亚', '德克士',
              'the cheesecake', '牛排', '披萨', 'pizza')),
    ('咖啡甜品', ('星巴克', '瑞幸', '库迪', 'manner', 'costa', '喜茶', '奈雪', '蜜雪', '茶百道',
                  '古茗', '甜品', '蛋糕')),
    ('火锅', ('海底捞', '呷哺', '小龙坎', '巴奴', '捞王', '谭鸭血', '楠火锅', '凑凑')),
    ('日本料理', ('吉野家', '味千', '元气寿司', '萨莉亚', '争鲜', '寿司')),
    ('小吃', ('沙县', '杨国福', '张亮麻辣烫', '兰州拉面', '老乡鸡', '老娘舅')),
    ('韩国料理', ('汉拿山', '权金城', '姜虎东')),
]

# 高德的通用类目：只说明"是餐饮"，说明不了菜系，判定时要跳过
GENERIC_TYPE_WORDS = (
    '餐饮服务', '中餐厅', '快餐厅', '外国餐厅', '休闲餐饮', '餐饮相关',
    '地方风味餐厅', '特色/地方风味餐厅', '其他', '综合酒楼',
)


def normalize_cuisine(name: str, type_path: list[str], tags: str) -> str:
    """把高德 type 归一成可读菜系。

    分三层，越具体越优先：
    1. type 里的**具体**菜系段（如「火锅店」「日本料理」）
    2. 标签/招牌菜（如必胜客 type 只是「快餐厅」，要靠标签里的「披萨」认出西餐）
    3. 只有通用 type 时退到通用映射（快餐厅 → 小吃）

    只看 type 会在「百味斋素菜馆」上判出北京菜（招牌菜里有北京菜标签），
    只看标签又会把必胜客、达美乐判成小吃，所以两层都要，且要按具体度排。
    """
    name_haystack = (name or '').lower()
    for cuisine, keywords in BRAND_RULES:
        if any(keyword.lower() in name_haystack for keyword in keywords):
            return cuisine

    specific = [part for part in type_path if part and part not in GENERIC_TYPE_WORDS]
    # 店名最具体（「好记·金陵宴·新淮扬」「一记面馆」「兰特伯爵西餐厅」），先看店名；
    # 再看高德的具体 type 段，最后才是标签和通用类目。
    for haystack in (name_haystack, ';'.join(specific), tags or '', ';'.join(type_path)):
        for cuisine, keywords in CUISINE_RULES:
            if any(keyword in haystack for keyword in keywords):
                return cuisine
    return '其他美食'

TIME_RANGE_RE = re.compile(r'\d{1,2}:\d{2}\s*-\s*\d{1,2}:\d{2}')


def read_key() -> str:
    for line in open(ENV_PATH, encoding='utf-8'):
        if line.startswith('AMAP_API_KEY='):
            return line.split('=', 1)[1].strip().strip('"\'')
    raise SystemExit('AMAP_API_KEY not found in travel.env')


def normalize_name(name: str) -> str:
    return BRACKET_RE.sub('', name or '').strip().lower()


def fetch_page(key: str, city: str, page: int):
    params = {
        'key': key, 'keywords': '美食', 'types': '050000', 'city': city,
        'citylimit': 'true', 'offset': 25, 'page': page, 'extensions': 'all',
    }
    url = API + '?' + urllib.parse.urlencode(params)
    with urllib.request.urlopen(url, timeout=25) as resp:
        data = json.load(resp)
    if str(data.get('status')) != '1':
        print(f'  ! {city} page{page} 失败: {data.get("info")}')
        return []
    return data.get('pois') or []


def pick_photo(poi) -> str:
    """优先取 store.is.autonavi.com 的门店图。

    实测两类图体积差一个数量级：store 约 35KB，aos-comment 常是 1MB+ 的 2048px 原图，
    一屏 30 张就是 30MB，前端代理第一次拉取会明显卡。所以先扫一遍小图域名，没有再退回。
    """
    urls = []
    for photo in poi.get('photos') or []:
        url = (photo.get('url') or '').strip()
        if not url:
            continue
        if url.startswith('http://'):
            url = 'https://' + url[len('http://'):]
        host = urllib.parse.urlparse(url).hostname or ''
        if host in USABLE_PHOTO_HOSTS and len(url) <= 200:
            urls.append((host, url))
    for preferred in ('store.is.autonavi.com', 'aos-comment.amap.com'):
        for host, url in urls:
            if host == preferred:
                return url
    return ''


def normalize_hours(raw: str) -> str:
    ranges = []
    for match in TIME_RANGE_RE.findall(raw or ''):
        compact = match.replace(' ', '')
        if compact not in ranges:
            ranges.append(compact)
    return ','.join(ranges)[:100]


def price_level(cost: float) -> str:
    if cost < 60:
        return 'low'
    if cost < 150:
        return 'medium'
    return 'high'


def to_record(poi, city: str, city_id: int):
    biz = poi.get('biz_ext') or {}
    try:
        rating = round(float(biz.get('rating') or 0), 2)
    except (TypeError, ValueError):
        return None
    if rating < MIN_RATING:
        return None
    photo = pick_photo(poi)
    if not photo:
        return None

    type_path = [(part or '').strip() for part in (poi.get('type') or '').split(';') if part]
    raw_tag = (poi.get('tag') or '').strip()
    name = (poi.get('name') or '').strip()[:100]
    cuisine = normalize_cuisine(name, type_path, raw_tag)

    location = (poi.get('location') or '').split(',')
    if len(location) != 2:
        return None
    lng, lat = location[0].strip(), location[1].strip()

    try:
        cost = float(biz.get('cost') or 0)
    except (TypeError, ValueError):
        cost = 0.0

    adname = (poi.get('adname') or '').strip()
    address = (poi.get('address') or '').strip()
    if adname and address and not address.startswith(adname):
        address = f'{adname}{address}'
    elif not address:
        address = adname

    tel = (poi.get('tel') or '').split(';')[0].strip()[:20]
    open_hours = normalize_hours(biz.get('open_time') or '')
    # 高德 tag 是一长串招牌菜名，直接塞进去卡片会变成关键词墙；只留前 4 个
    tag_parts = [part.strip() for part in raw_tag.replace('，', ',').split(',') if part.strip()]
    tag = '·'.join(tag_parts[:3])[:60]
    description = f'高德收录门店，位于{adname or city}，分类为{cuisine}。'
    if not name:
        return None

    return {
        'name': name,
        'city_id': city_id,
        'address': address[:200],
        'latitude': lat,
        'longitude': lng,
        'rating': rating,
        'price_level': price_level(cost) if cost else None,
        'average_cost': round(cost, 2) if cost else None,
        'cuisine_type': cuisine,
        'feature': tag or None,
        'phone': tel or None,
        'opening_hours': open_hours or None,
        'image_url': photo,
        'description': description[:200],
    }


def sql_escape(value) -> str:
    if value is None:
        return 'NULL'
    if isinstance(value, (int, float)):
        return str(value)
    text = str(value).replace('\\', '\\\\').replace("'", "''")
    return f"'{text}'"


def main() -> None:
    if len(sys.argv) < 4:
        raise SystemExit(__doc__)
    existing_path, sql_path, json_path = sys.argv[1], sys.argv[2], sys.argv[3]

    existing = set()
    for line in open(existing_path, encoding='utf-8'):
        line = line.rstrip('\n')
        if not line:
            continue
        city_id, _, name = line.partition('\t')
        existing.add((city_id.strip(), normalize_name(name)))

    key = read_key()
    records = []
    for city, city_id in CITY_IDS.items():
        candidates = []
        for page in (1, 2, 3):
            candidates.extend(fetch_page(key, city, page))
            time.sleep(0.4)
        # 按菜系分组后轮转取样，避免同城清一色火锅店
        buckets: dict[str, list] = {}
        seen_names = set()
        for poi in candidates:
            record = to_record(poi, city, city_id)
            if not record:
                continue
            key_name = normalize_name(record['name'])
            if key_name in seen_names:
                continue
            if (str(city_id), key_name) in existing:
                continue
            seen_names.add(key_name)
            buckets.setdefault(record['cuisine_type'], []).append(record)

        picked = []
        round_index = 0
        while len(picked) < TARGET_PER_CITY:
            added = False
            for cuisine in list(buckets):
                if round_index < len(buckets[cuisine]):
                    picked.append(buckets[cuisine][round_index])
                    added = True
                    if len(picked) >= TARGET_PER_CITY:
                        break
            if not added:
                break
            round_index += 1

        print(f'{city}: 候选 {len(candidates)} → 采用 {len(picked)}（菜系 {len(buckets)} 种）')
        records.extend(picked)

    columns = ['name', 'city_id', 'address', 'latitude', 'longitude', 'rating',
               'price_level', 'average_cost', 'cuisine_type', 'feature', 'phone',
               'opening_hours', 'image_url', 'description']
    with open(sql_path, 'w', encoding='utf-8', newline='\n') as out:
        out.write('SET NAMES utf8mb4;\n')
        for index in range(0, len(records), 50):
            chunk = records[index:index + 50]
            values = ',\n'.join(
                '(' + ', '.join(sql_escape(record[column]) for column in columns) + ')'
                for record in chunk
            )
            out.write(f"INSERT INTO restaurant ({', '.join(columns)}) VALUES\n{values};\n")
    with open(json_path, 'w', encoding='utf-8') as out:
        json.dump(records, out, ensure_ascii=False, indent=1)

    print(f'\n合计 {len(records)} 条 → {sql_path}')


if __name__ == '__main__':
    main()
