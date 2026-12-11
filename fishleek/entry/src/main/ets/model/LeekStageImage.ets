/**
 * 韭菜阶段图片资源管理
 */
export class LeekStageImage {
  static getImageUrl(stage: number): Resource {
    switch (stage) {
      case 1:
        return $r('app.media.sprout')
      case 2:
        return $r('app.media.mature')
      case 3:
        return $r('app.media.gold')
      case 4:
        return $r('app.media.king')
      default:
        return $r('app.media.seed')
    }
  }
}
