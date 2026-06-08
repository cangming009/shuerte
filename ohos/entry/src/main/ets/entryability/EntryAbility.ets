
import common from '@ohos.app.ability.common';
import { commentManager } from '@kit.AppGalleryKit';
import {
  FlutterAbility,
  FlutterEngine,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult
} from '@ohos/flutter_ohos';
import { GeneratedPluginRegistrant } from '../plugins/GeneratedPluginRegistrant';

const SUPPORT_CHANNEL_NAME = 'me.cangming.shuerte/support';

class SupportChannelHandler implements MethodCallHandler {
  private context: common.UIAbilityContext;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'requestReview':
        this.requestReview(result);
        break;
      case 'openFeedbackEmail':
        result.success(false);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  private requestReview(result: MethodResult): void {
    commentManager.showCommentDialog(this.context)
      .then((): void => {
        result.success(true);
      })
      .catch((error: Error): void => {
        result.error('review_unavailable', error.message, null);
      });
  }
}

export default class EntryAbility extends FlutterAbility {
  configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    GeneratedPluginRegistrant.registerWith(flutterEngine)
    new MethodChannel(flutterEngine.dartExecutor, SUPPORT_CHANNEL_NAME)
      .setMethodCallHandler(new SupportChannelHandler(this.context as common.UIAbilityContext))
  }
}
