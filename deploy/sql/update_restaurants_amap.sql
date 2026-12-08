-- 餐厅真实门店照片补全（高德 POI）
-- 由 deploy/scripts/enrich_restaurants_amap.py 生成，按 id UPDATE，可重复执行
SET NAMES utf8mb4;

UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/6a9c0cd1ee52eccd7bab95e9c54332f6', rating = 4.60, address = '前门大街30号' WHERE id = 1;  -- 全聚德烤鸭店(前门店) -> 全聚德(前门店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/3ab91e477b4712370000001520684042?type=pic', rating = 4.60, address = '王府井大街301号喜悦购物中心5层' WHERE id = 2;  -- 大董烤鸭店(工体店) -> 大董(王府井喜悦购物中心店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/eac31f892136406e5c062cd07a13e3d6', rating = 4.60, address = '豫园路87号' WHERE id = 3;  -- 南翔馒头店 -> 南翔馒头店(城隍庙店) (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/c2eb5d09dfb036681b6684689a47d609', rating = 4.60, address = '豫园路115号' WHERE id = 4;  -- 绿波廊 -> 绿波廊酒楼(豫园总店) (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/fd95d0ed512996c0f84c982949efb5c5', rating = 4.70, address = '文昌南路2号' WHERE id = 5;  -- 广州酒家(文昌总店) -> 广州酒家(文昌总店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/62e189e1d7ca3128dacfbe175880bd73', rating = 4.60, address = '侨光西路11号五层(海珠广场地铁站B1口步行230米)' WHERE id = 6;  -- 点都德(聚福楼店) -> 点都德(星寰店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/2069bdea035908076c03f2d80341622c', rating = 4.70, address = '倪家桥路11-2号' WHERE id = 8;  -- 蜀九香火锅(玉林店) -> 蜀九香火锅(玉林店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/bc86fc8915e75f905f26404ed15e6eb4', rating = 4.60, address = '西湖街道孤山路30号(近平湖秋月)' WHERE id = 10;  -- 楼外楼(孤山路店) -> 楼外楼(杭州西湖风景名胜区店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/5977f1c74069af0e3e802f01806c46ef', rating = 4.60, address = '贡院街111-1号1-4层' WHERE id = 11;  -- 南京大牌档(夫子庙店) -> 南京大牌档(夫子庙贡院街店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=stffc0d30c-36dc-44ef-8bed-263977e4969d&user=search&operate=original', rating = 4.30, address = '民主路69号附4号(司门口民主巷小区西门旁)' WHERE id = 12;  -- 蔡林记(户部巷店) -> 蔡林记(户部巷店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/e2f616386417a2041b0327bc04114080', rating = 4.70, address = '环岛南路308号-1号' WHERE id = 14;  -- 临家闽南菜(环岛路店) -> 临家闽南菜(环岛路店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/9f724c700fded871839f40dae0efc3cb', rating = 4.60, address = '东堂子胡同77号(励骏酒店旁)' WHERE id = 17;  -- 厉家菜(金宝街店) -> 厉家菜(北京金宝街店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/4b7d9bedcbdb8eff378f08fef54cfed2', rating = 4.70, address = '南池子大街11号故宫东门旁(距趣拿步行780m)' WHERE id = 19;  -- 四季民福烤鸭店(故宫店) -> 四季民福烤鸭店(故宫店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/47a6695247cd96537ea5956a2bd6fd42', rating = 4.60, address = '鼓楼东大街311号(鼓楼湾东南角)' WHERE id = 20;  -- 姚记炒肝店(鼓楼店) -> 姚记炒肝店(鼓楼店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=stc56029d4-8f36-4428-b61d-aded6ac2fe6d&user=search&operate=original', rating = 4.60, address = '北京城区牛街春风社区牛街8号楼' WHERE id = 21;  -- 紫光园(牛街店) -> 紫光园·烤鸭·北京菜(牛街北京总店) (score 8)
UPDATE restaurant SET image_url = 'https://img.alicdn.com/imgextra/i1/3695320962/O1CN01Owhdwj1Iydhzt583n_!!3695320962-0-kbcontentapng.jpg', rating = 4.60, address = '护国寺大街93号(平安里地铁站B东北口步行250米)' WHERE id = 22;  -- 护国寺小吃(护国寺总店) -> 护国寺小吃(护国寺西巷店) (score 8)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/e49c66e504d5bc05dd0f48e2/comment/content_service__1774096203988_12338601_1774096207850_14186224.jpg', rating = 4.50, address = '鼓楼东大街68号院北门西240米' WHERE id = 23;  -- 南锣肥猫烤鱼(南锣鼓巷店) -> 南锣肥猫烤鱼(南锣鼓巷店) (score 11)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B00151F26F/comment/5ebab475d04aa17cadc00174fd2eb82c_2048_2048_80.jpg', rating = 4.60, address = '福州路556号(近浙江中路)' WHERE id = 24;  -- 老正兴菜馆(福州路店) -> 老正兴菜馆(福州路店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/323cf19e2c7da1196bb26bd5597906f7', rating = 4.50, address = '长宁路88号King88广场3楼' WHERE id = 25;  -- 兰心餐厅 -> 兰心餐厅(KING88广场店) (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=stded17c12-851b-4ca5-84d8-41f2d66c9704&user=search&operate=original', rating = 4.50, address = '上海城区黄河路97号' WHERE id = 26;  -- 小杨生煎(吴江路店) -> 小杨生煎(上海黄河路店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/05e123536eb32150b49ed3b1d6cf37ab', rating = 4.70, address = '肇嘉浜路407(嘉善路地铁站5号口步行230米)' WHERE id = 27;  -- 人和馆(新天地店) -> 人和馆(徐汇店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=stc3067a92-e674-41b5-91e9-ff9987b12cfc&user=search&operate=original', rating = 4.20, address = '花木街道锦绣路11号2幢一层101室A区' WHERE id = 28;  -- Seesaw Coffee(愚园路店) -> Seesaw Coffee(上海锦绣路店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=st937b1da8-c197-4577-8dbf-b6aa2fa036cd&user=search&operate=original', rating = 4.70, address = '第十甫路20号1-5层(黄沙地铁站B口步行490米)' WHERE id = 29;  -- 陶陶居(第十甫路总店) -> 陶陶居酒家(第十甫路总店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/9599a2fb26da5659cdb75e680049177f', rating = 4.70, address = '天河东路168号1-2楼' WHERE id = 30;  -- 炳胜品味(天河店) -> 炳胜品味(天河店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/671c4aca9df48b1c4c6dc9d772720ae8', rating = 4.20, address = '文明路199号首层' WHERE id = 31;  -- 银记肠粉店(文明路店) -> 银记肠粉店(文明分店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/6aaf0b1c330adefa7742de5631b3c282', rating = 4.70, address = '西湖路68号201、301房' WHERE id = 32;  -- 大鸽饭(客村店) -> 大鸽饭(北京路店) (score 8)
UPDATE restaurant SET image_url = 'https://img.alicdn.com/imgextra/i1/O1CN01RxhfSE2803jxSBT2C_!!6000000007869-2-tps-332-336.png', rating = 4.20, address = '深南大道7788号负一层B1028-B1031、KB1027-KB1029、KB1036-KB1039号商铺' WHERE id = 35;  -- 农耕记(车公庙店) -> 农耕记·湖南土菜(东海缤纷天地店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/4709953a67f036d9e38508f5541529da', rating = 4.10, address = '振兴路' WHERE id = 37;  -- 乐记海鲜(蛇口店) -> 乐记海鲜砂锅粥大排档 (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/09e847cdc437a35018723555e77f2857', rating = 4.30, address = '燕南路88号中泰燕南名庭1层(沃尔玛超市)' WHERE id = 38;  -- 木屋烧烤(华强北店) -> 木屋烧烤(燕南店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/e6da6e37e8fa888b446378b3570a3967', rating = 4.10, address = '府南街道石人南路41号' WHERE id = 39;  -- 陈麻婆豆腐(青羊正街店) -> 陈麻婆豆腐 (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/62a74b363c0b56c232d5cc14fa1c976e', rating = 2.90, address = '一环路西一段与大石西一街交叉口东北60米' WHERE id = 40;  -- 马旺子川小馆(宽窄巷子店) -> 川小馆 (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/a238375d0bc5e5af7634ca6260f3652a', rating = 4.50, address = '城守街88号(春熙路地铁站A口步行250米)' WHERE id = 41;  -- 巴蜀大将火锅(春熙路店) -> 巴蜀大将火锅(春熙店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/9b3ab15a3a06dd9a03c452fb2a5d6bbf', rating = 3.70, address = '永康西路601号附1-14号阳光花园' WHERE id = 42;  -- 甘记肥肠粉(总店) -> 甘记肥肠粉 (score 10)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0IA7Z994U/comment/00C8FFD3_6B87_47BE_BF21_8584C7495AE2_L0_001_1280_170_1766682653692_27300194.jpg', rating = 4.60, address = '成华大道杉板桥路266号龙湖滨江天街A馆5层11-12-15号' WHERE id = 43;  -- 麻辣空间(天府三街店) -> 麻辣空间·清油火锅(龙湖滨江天街店) (score 8)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0H2P7SMEN/comment/274F2CBE_A099_4ADD_85E7_E057A02D9721_L0_001_2016_151_1759506562157_69089377.jpg', rating = 4.60, address = '东大街298号(大差市地铁站F口步行360米)' WHERE id = 44;  -- 西安饭庄(东大街店) -> 西安饭庄·非遗(东大街总店) (score 8)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0FFK653ZV/comment/content_media_external_file_76679_ss__1769161408410_63467518.jpg', rating = 4.30, address = '解放路103号民生百货(解放路店)' WHERE id = 45;  -- 子午路张记肉夹馍 -> 子午路张记肉夹馍 (score 11)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0LKPR05WA/comment/202602_25-20595_1772024396412_73096151.jpg', rating = 4.00, address = '西一路街道新明街通济中坊二号院一号楼1102室' WHERE id = 46;  -- 老孙家泡馍(骡马市店) -> 老孙家泡馍 (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/7a219050739ff90c0000002575334537?type=pic', rating = 4.60, address = '群光广场西南门旁(钟楼地铁站G1口步行330米)' WHERE id = 47;  -- 魏家凉皮(钟楼店) -> 魏家凉皮(东大街店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=st59fb6d0a-48a0-477f-b3eb-f95cdffc5190&user=search&operate=original', rating = 4.50, address = '平海路245号湖滨in77B区2楼(近音乐喷泉)' WHERE id = 49;  -- 外婆家(湖滨店) -> 外婆家(湖滨店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=stdcc12055-8642-4c5c-ad45-41aa171d70c3&user=search&operate=original', rating = 4.70, address = '龙井路83号(浙江宾馆后门斜对面)' WHERE id = 50;  -- 绿茶餐厅(龙井路店) -> 绿茶餐厅(龙井路店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/41d656b9d4bb0eef5b94ca5faac97e87', rating = 4.60, address = '仁和路83-1号(龙翔桥地铁站C口步行210米)' WHERE id = 51;  -- 知味观(仁和路总店) -> 知味观(湖滨总店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/a2b13dd24e23a658efe8c251a4c3b9f4', rating = 4.70, address = '解放路154号' WHERE id = 52;  -- 奎元馆(解放路店) -> 奎元馆(解放路店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/2affffb59566a87a0000009375818568?type=pic', rating = 4.70, address = '圣塘景区1号' WHERE id = 53;  -- 湖畔居茶楼(湖滨店) -> 杭州湖畔居茶楼(湖滨店) (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/cdc5cccc40f5497a4c291e3572a60e42', rating = 4.30, address = '民生路5号第一层(山城羊肉馆对面)' WHERE id = 54;  -- 珮姐老火锅(较场口店) -> 珮姐老火锅(较场口店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=st4db7ea03-cc35-40e1-994a-3f2b983e4490&user=search&operate=original', rating = 4.10, address = '观音桥街道建新北路八支路34号附7号3-15' WHERE id = 55;  -- 周师兄火锅(观音桥店) -> 周师兄火锅冒菜(观音桥·龙湖新壹街A馆店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/356b34de38268dcb3e398dca6e89a319', rating = 3.80, address = '解放碑街道八一路183号一层补1-2号八一美食街26号' WHERE id = 56;  -- 山城小汤圆(解放碑店) -> 巴渝正月山城小汤圆(国美店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/b1412d591af7ed2f4cdecaef8535002d', rating = 4.20, address = '邹容路151号邹容广场A座6层' WHERE id = 57;  -- 陶然居(大坪店) -> 陶然居(解放碑店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=st5ac885f8-acbc-4469-af8c-759adeaf9d35&user=search&operate=original', rating = 4.60, address = '泰昌路64号4-6' WHERE id = 58;  -- 朝天门火锅(南滨路店) -> 朝天门火锅(长嘉汇江景旗舰店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=st4e59a81c-8dd5-4876-9cdf-1e3afe32ebe2&user=search&operate=original', rating = 4.60, address = '观前街太监弄15号' WHERE id = 59;  -- 松鹤楼(观前街店) -> 松鹤楼(观前店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/d50ee80e2f2dc1f1e08a73acf5fc5624', rating = 4.50, address = '太监弄43号(察院场地铁站2东南口步行380米)' WHERE id = 60;  -- 得月楼(太监弄店) -> 得月楼(观前店) (score 8)
UPDATE restaurant SET image_url = 'https://img.alicdn.com/imgextra/i1/3695320962/O1CN01FOyp8d1IydiVUNmmr_!!3695320962-0-kbcontentapng.jpg', rating = 4.70, address = '十全街624号' WHERE id = 61;  -- 同得兴(十全街店) -> 同得兴面馆Since·1995(十全街店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/418ba8068a2af11fbaaa7a9f409ee969', rating = 4.30, address = '悬桥巷地铁站悬临通道2号口步行340米' WHERE id = 62;  -- 朱鸿兴(观前店) -> 朱鸿兴(观前店) (score 11)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0FFKFZ5PD/comment/7036CE9B_824B_4BB1_9FA0_AE8064D44D03_L0_001_800_800_1747211022313_26257534.jpg', rating = 4.60, address = '观前街86号' WHERE id = 63;  -- 黄天源(观前街店) -> 黄天源 (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/9a7292e8807dc907e4461f2788324b3b', rating = 4.60, address = '汉中路27号友谊广场5楼c区域' WHERE id = 64;  -- 南京大牌档(德基广场店) -> 南京大牌档(暂停营业) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/74b52d1e9d87c4c1e11c129a593d9370', rating = 4.60, address = '云南北路32号(近湖南路狮子桥、近地铁一号线玄武门地铁站)' WHERE id = 65;  -- 马祥兴菜馆(云南北路店) -> 清真马祥兴菜馆(湖南路店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/6e5815251414fc301c3d0fe2c01aa735', rating = 4.90, address = '朝天宫街道评事街打钉巷1号' WHERE id = 66;  -- 李记清真馆(明瓦廊店) -> 李记清真馆(打钉巷店)(南京) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/1d69c9bfcf1661e729c8155d35a4050b', rating = 4.70, address = '中山东路198号龙台国际大厦星巴克旁' WHERE id = 67;  -- 小潘记鸭血粉丝汤 -> 小潘记鸭血粉丝汤 (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/query_pic?id=stffc0d30c-36dc-44ef-8bed-263977e4969d&user=search&operate=original', rating = 4.30, address = '民主路69号附4号(司门口民主巷小区西门旁)' WHERE id = 69;  -- 户部巷蔡林记(户部巷店) -> 蔡林记(户部巷店) (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/5659c81a4f8c7d74c6200b166ff45ec6', rating = 4.70, address = '新华路243号(取水楼地铁站D口步行400米)' WHERE id = 70;  -- 湖锦酒楼(汉口店) -> 湖锦酒楼(北湖店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/92239ba662b22a300000002425728507?type=pic', rating = 4.60, address = '中山大道667号、669号吉庆民俗街一期1区1栋1层3商室1-114' WHERE id = 71;  -- 老通城(吉庆街店) -> 老通城豆皮大王(吉庆街店) (score 8)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0FFF9ZX8T/comment/f6775b72f5b9f63f49d8fd355a812bcc_2048_2048_80.jpg', rating = 4.50, address = '解放大道696号国际会展中心东侧5楼' WHERE id = 72;  -- 艳阳天(解放大道店) -> 艳阳天·非遗楚菜(武展店) (score 8)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B001B170N1/comment/7e43da479387c1106dc2059995957598_2048_2048_80.jpg', rating = 4.10, address = '司门口中华路街道解放路459号户部巷' WHERE id = 73;  -- 四季美汤包(户部巷店) -> 四季美汤包(户部巷店) (score 11)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/db1a34a0cbc77b49dd3705694ec0f4b5', rating = 4.50, address = '解放西路153号' WHERE id = 74;  -- 费大厨辣椒炒肉(五一广场店) -> 费大厨辣椒炒肉(解放西店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/7af8f736906d888c0000002330002474?type=pic', rating = 4.60, address = '湘江中路36号海信厂场(人民西路和湘江中路交叉口东北角)' WHERE id = 75;  -- 文和友老长沙龙虾馆(海信广场店) -> 文和友老长沙龙虾馆(海信店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/95ab7f1e0f8f4dd982433aeda7333135', rating = 4.30, address = '坡子街一号地块商业楼107' WHERE id = 77;  -- 黑色经典臭豆腐(坡子街店) -> 黑色经典臭豆腐(星月楼店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/c368806a92fa32fdcef81283e70e7b4c', rating = 4.50, address = '中山路22-24号' WHERE id = 79;  -- 黄则和花生汤(中山路店) -> 黄则和花生汤(中山路总店) (score 8)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0JD47KVFY/comment/content_media_external_file_1210841_ss__1757144355827_11255769.jpg', rating = 4.50, address = '担水巷30号' WHERE id = 80;  -- 阿杰五香(八市店) -> 八市阿杰五香(厦门旗舰店) (score 8)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0FFK6AMQ6/comment/A881918B_506E_49D1_9A08_1A0C2D935DB0_L0_001_1512_201_1760707260430_65507104.jpg', rating = 4.50, address = '湖滨东路99号厦门万象城L3层L327' WHERE id = 81;  -- 宴遇(中华城店) -> 宴遇(厦门万象城店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/8ad1eb26f5c756e5a7a4004911aadc7f', rating = 4.60, address = '民族路76号' WHERE id = 82;  -- 沙茶面(乌糖沙茶面) -> 乌糖沙茶面 (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/64ec2f0a33670ae10fff6118c2523782', rating = 4.70, address = '鹭江道54号' WHERE id = 83;  -- 鹭江宾馆观海餐厅 -> 鹭江宾馆 (score 10)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/b2ab9ca04cc1f54bdb7465ace4b96b5c', rating = 4.30, address = '中山路146号(中山路地铁站D口步行270米)' WHERE id = 84;  -- 春和楼(中山路店) -> 春和楼(中山路总店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/2f52d01cfca7aa815803de7a18a7339b', rating = 4.70, address = '上清路12号' WHERE id = 85;  -- 双合园(台东店) -> 双合园·海鲜水饺青岛菜(上清路店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/fe02818b8c8796810000003483244183?type=pic', rating = 4.20, address = '江宁路与河北路交叉口东50米' WHERE id = 88;  -- 劈柴院豆腐脑 -> 劈柴院豆腐脑 (score 11)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0FFHGPLPT/comment/content_media_external_file_1000011010_ss__1766720061720_52282195.jpg', rating = 4.10, address = '白塔路114号6号商铺(近东风东路)' WHERE id = 89;  -- 建新园(东风西路店) -> 建新园·云南过桥米线(白塔路店) (score 8)
UPDATE restaurant SET image_url = 'https://aos-comment.amap.com/B0367069W1/comment/content_media_external_file_1000047285_ss__1759287544253_41930415.jpg', rating = 4.60, address = '北京路98号昆明锦江大酒店' WHERE id = 90;  -- 福照楼(翠湖店) -> 福照楼(锦江店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/3c76d05d742a3977f6c5520827178866', rating = 4.60, address = '龙城街道办事处米兰园小区D7-01独立商铺' WHERE id = 91;  -- 老滇山寨(南亚店) -> 老滇山寨·云南民族特色菜(呈贡店) (score 8)
UPDATE restaurant SET image_url = 'https://store.is.autonavi.com/showpic/d51ae77ff5b97382c36bbe1151f95dd2', rating = 4.70, address = '染布巷10号' WHERE id = 92;  -- 文山荷鲜居 -> 文山荷鲜居(文山早点) (score 10)

-- 命中 77 个，未匹配 16 个
-- SKIP id=7 小龙坎火锅(春熙路店)：匹配到但无照片
-- SKIP id=9 德发长饺子馆：无可靠匹配
-- SKIP id=13 炊烟时代(步行街店)：无可靠匹配
-- SKIP id=15 船歌鱼水饺(麦岛路店)：无可靠匹配
-- SKIP id=16 翠湖宾馆中餐厅：无可靠匹配
-- SKIP id=18 桂满陇(西湖银泰店)：无可靠匹配
-- SKIP id=33 潮汕牛肉火锅(岗顶店)：无可靠匹配
-- SKIP id=34 潮乐园(福田店)：匹配到但无照片
-- SKIP id=36 八合里海记牛肉店(南山店)：无可靠匹配
-- SKIP id=48 醉长安(大唐不夜城店)：无可靠匹配
-- SKIP id=68 金陵饭店梅苑：无可靠匹配
-- SKIP id=76 炊烟时代(坡子街店)：匹配到但无照片
-- SKIP id=78 大龙燚火锅(解放西路店)：无可靠匹配
-- SKIP id=86 船歌鱼水饺(云霄路店)：匹配到但无照片
-- SKIP id=87 开海红岛海鲜(崂山店)：无可靠匹配
-- SKIP id=93 咖啡厂牌·光宗三号：无可靠匹配
