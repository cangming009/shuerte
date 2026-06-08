import 'dart:math';

import '../models/poem.dart';

class PoemDataService {
  const PoemDataService._();

  static const List<Poem> poems = [
    Poem(
      title: '静夜思',
      author: '李白',
      lines: ['床前明月光，', '疑是地上霜。', '举头望明月，', '低头思故乡。'],
    ),
    Poem(
      title: '春晓',
      author: '孟浩然',
      lines: ['春眠不觉晓，', '处处闻啼鸟。', '夜来风雨声，', '花落知多少。'],
    ),
    Poem(
      title: '登鹳雀楼',
      author: '王之涣',
      lines: ['白日依山尽，', '黄河入海流。', '欲穷千里目，', '更上一层楼。'],
    ),
    Poem(
      title: '悯农',
      author: '李绅',
      lines: ['锄禾日当午，', '汗滴禾下土。', '谁知盘中餐，', '粒粒皆辛苦。'],
    ),
    Poem(
      title: '咏鹅',
      author: '骆宾王',
      lines: ['鹅，鹅，鹅，', '曲项向天歌。', '白毛浮绿水，', '红掌拨清波。'],
    ),
    Poem(
      title: '江雪',
      author: '柳宗元',
      lines: ['千山鸟飞绝，', '万径人踪灭。', '孤舟蓑笠翁，', '独钓寒江雪。'],
    ),
    Poem(
      title: '寻隐者不遇',
      author: '贾岛',
      lines: ['松下问童子，', '言师采药去。', '只在此山中，', '云深不知处。'],
    ),
    Poem(
      title: '鹿柴',
      author: '王维',
      lines: ['空山不见人，', '但闻人语响。', '返景入深林，', '复照青苔上。'],
    ),
    Poem(
      title: '绝句',
      author: '杜甫',
      lines: ['两个黄鹂鸣翠柳，', '一行白鹭上青天。', '窗含西岭千秋雪，', '门泊东吴万里船。'],
    ),
    Poem(
      title: '望庐山瀑布',
      author: '李白',
      lines: ['日照香炉生紫烟，', '遥看瀑布挂前川。', '飞流直下三千尺，', '疑是银河落九天。'],
    ),
  ];

  static Poem randomPoem([Random? random]) {
    final picker = random ?? Random();
    return poems[picker.nextInt(poems.length)];
  }
}
