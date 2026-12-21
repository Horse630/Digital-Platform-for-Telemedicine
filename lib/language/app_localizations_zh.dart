// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '遠距醫療數位平台';

  @override
  String get appTagline => '把遠距照護、預約和後續跟進放在同一個地方。';

  @override
  String get username => '使用者名稱';

  @override
  String get password => '密碼';

  @override
  String get email => '電郵';

  @override
  String get confirmPassword => '確認密碼';

  @override
  String get enterUsername => '請輸入使用者名稱';

  @override
  String get enterPassword => '請輸入密碼';

  @override
  String get enterUsernameAndPassword => '請輸入使用者名稱和密碼。';

  @override
  String get enterValidEmail => '請輸入有效的電郵。';

  @override
  String get usernameRule => '請使用 3 至 40 個英文字母、數字、點、底線或連字號。';

  @override
  String get atLeast8 => '請至少使用 8 個字元。';

  @override
  String get samePasswordTwice => '請輸入兩次相同的密碼。';

  @override
  String get signIn => '登入';

  @override
  String get continueAs => '直接登入';

  @override
  String get createAccount => '建立帳號';

  @override
  String get forgotPassword => '忘記密碼？';

  @override
  String get resetPasswordTitle => '重設密碼';

  @override
  String get resetPasswordHint => '輸入帳號的電郵。寄出重設電郵的功能尚未接上。';

  @override
  String get sendResetLink => '傳送重設連結';

  @override
  String get resetEmailNotSent => '重設電郵尚未寄出。';

  @override
  String get createAccountAction => '建立帳號';

  @override
  String get creating => '建立中...';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get patient => '病人';

  @override
  String get doctor => '醫生';

  @override
  String get admin => '管理員';

  @override
  String welcomeBack(String name) {
    return '歡迎回來，$name';
  }

  @override
  String welcomeUser(String name) {
    return '歡迎，$name';
  }

  @override
  String get doctorDashboard => '醫生主頁';

  @override
  String get patientDashboard => '病人主頁';

  @override
  String get adminDashboard => '管理員主頁';

  @override
  String get navHome => '主頁';

  @override
  String get navAppointments => '預約';

  @override
  String get navMessages => '訊息';

  @override
  String get noMessages => '還沒有訊息。';

  @override
  String get noMessagesHint => '可以從預約向醫生或病人傳訊息。';

  @override
  String get messageAction => '傳訊息';

  @override
  String get send => '傳送';

  @override
  String get messageHint => '輸入訊息';

  @override
  String get messageSent => '已傳送';

  @override
  String get messageRead => '已讀';

  @override
  String get patientProfile => '病人資料';

  @override
  String get msgEnterMessage => '請輸入訊息。';

  @override
  String get msgMessageTooLong => '訊息請保持在 500 字以內。';

  @override
  String get msgCannotMessageYourself => '不能傳訊息給自己。';

  @override
  String get msgPersonNotFound => '找不到這個人。';

  @override
  String get msgMessagesUnread => '無法讀取訊息。';

  @override
  String get msgMessageFailed => '訊息要求失敗。';

  @override
  String get navConsultation => '會議';

  @override
  String get navProfile => '個人資料';

  @override
  String get overview => '概覽';

  @override
  String get coreServices => '主要服務';

  @override
  String get otherServices => '其他服務';

  @override
  String get nextAppointment => '下一個預約';

  @override
  String get notScheduled => '尚未安排';

  @override
  String get noActiveOrder => '沒有進行中的訂單';

  @override
  String get appointmentsSubtitle => '預約一次遠距診症';

  @override
  String get consultationTitle => '會議';

  @override
  String get consultationSubtitle => '主持或加入看診';

  @override
  String get todayMeetings => '今天的看診';

  @override
  String get joinMeetingTitle => '加入會議';

  @override
  String get roomNumber => '房號';

  @override
  String get saveRoomNumber => '儲存房號';

  @override
  String get hostMeeting => '主持會議';

  @override
  String get noMeetingsToday => '今天沒有已預約的看診。';

  @override
  String get noOpenMeetings => '目前沒有可以加入的會議。';

  @override
  String get joinWindowHint => '預約時間前 10 分鐘起可以加入。';

  @override
  String get joinMeeting => '加入';

  @override
  String get waitingRoom => '候診室';

  @override
  String get waitingForDoctor => '等候醫生允許進入。';

  @override
  String get letThemIn => '允許進入';

  @override
  String patientWaiting(String name) {
    return '$name 正在等候';
  }

  @override
  String get inTheMeeting => '會議中';

  @override
  String meetingWith(String name) {
    return '正在與 $name 會議';
  }

  @override
  String get endMeeting => '結束會議';

  @override
  String get meetingEnded => '這場會議已結束。';

  @override
  String get meetingsRoleHint => '會議供醫生和病人使用。';

  @override
  String get videoNotSent => '正在等候對方的鏡頭。';

  @override
  String get meetingChat => '聊天';

  @override
  String get meetingChatHint => '輸入訊息';

  @override
  String get sendChat => '送出';

  @override
  String get noMeetingChat => '這場會議還沒有訊息。';

  @override
  String get muteMic => '關閉麥克風';

  @override
  String get unmuteMic => '開啟麥克風';

  @override
  String get turnCameraOff => '關閉鏡頭';

  @override
  String get turnCameraOn => '開啟鏡頭';

  @override
  String get cameraBlocked => '請允許使用鏡頭和麥克風，然後重新開啟會議。';

  @override
  String get cameraBusy => '這個瀏覽器開不到鏡頭。你仍然可以看見和聽到對方。';

  @override
  String get msgNotLetIn => '醫生尚未讓你進入。';

  @override
  String get selectMeeting => '可加入的會議';

  @override
  String get msgOnlyDoctorHosts => '只有醫生可以主持會議。';

  @override
  String get msgOnlyDoctorRoom => '只有醫生可以更改房號。';

  @override
  String get msgJoinWindow => '預約時間前 10 分鐘起才可以加入。';

  @override
  String get msgDoctorNotOpened => '醫生尚未開啟這場會議。';

  @override
  String get msgRoomNumberRule => '房號請使用 4 至 12 個英文字母或數字。';

  @override
  String get msgCannotOpenMeeting => '你不能開啟這場會議。';

  @override
  String get msgMeetingFailed => '會議請求失敗。';

  @override
  String get sickLeave => '病假紙';

  @override
  String get sickLeaveSubtitle => '只供閱讀的證明';

  @override
  String get sickLeaveDoctorHint => '選擇已預約的病人，然後填寫證明。發出後不能再改。';

  @override
  String get sickLeavePatientHint => '醫生發出的證明只供閱讀，你可以下載。';

  @override
  String get issueCertificate => '簽發證明';

  @override
  String get selectAppointment => '已預約的病人';

  @override
  String get noAppointedPatients => '還沒有已預約的病人。';

  @override
  String get noSickLeave => '還沒有證明。';

  @override
  String get patientAddress => '病人地址';

  @override
  String get unfitFor => '不適宜';

  @override
  String get sickFrom => '由';

  @override
  String get sickUntil => '至';

  @override
  String get numberOfDays => '日數';

  @override
  String get sickness => '病況';

  @override
  String get doctorSignature => '醫生簽名';

  @override
  String get dateOfIssue => '簽發日期';

  @override
  String get referenceNumber => '參考編號';

  @override
  String get toWhom => '敬啟者：';

  @override
  String get certifyDoctor => '本人';

  @override
  String get herebyCertify => '現證明';

  @override
  String get sickCertTitle => '病假證明';

  @override
  String get downloadCertificate => '下載';

  @override
  String get licenceNumber => '牌照編號';

  @override
  String get msgOnlyDoctorIssues => '只有醫生可以簽發證明。';

  @override
  String get msgChoosePatient => '請選擇已預約的病人。';

  @override
  String get msgEnterAddress => '請輸入病人地址。';

  @override
  String get msgAddressTooLong => '地址請少於 200 個字。';

  @override
  String get msgEnterUnfit => '請填寫不適宜的事項。';

  @override
  String get msgUnfitTooLong => '這一行請少於 120 個字。';

  @override
  String get msgEnterSickness => '請填寫病況。';

  @override
  String get msgSicknessTooLong => '病況請少於 300 個字。';

  @override
  String get msgEnterSignature => '請輸入簽名。';

  @override
  String get msgSignatureTooLong => '簽名請少於 80 個字。';

  @override
  String get msgEnterStartDate => '請選擇開始日期。';

  @override
  String get msgEnterEndDate => '請選擇結束日期。';

  @override
  String get msgBadSickDates => '結束日期不可早於開始日期。';

  @override
  String get msgCertificateExists => '這次預約已經有證明。';

  @override
  String get msgAppointmentMissingSick => '找不到該預約。';

  @override
  String get msgCannotOpenCertificate => '你不能開啟這張證明。';

  @override
  String get msgCertificateNotFound => '找不到這張證明。';

  @override
  String get msgSickLeaveFailed => '病假請求失敗。';

  @override
  String get msgSickLeaveUnread => '無法讀取病假列表。';

  @override
  String get payment => '付款';

  @override
  String get paymentSubtitle => '診症和送藥費用';

  @override
  String get medicationDelivery => '藥物配送';

  @override
  String get medicationDeliverySubtitle => '追蹤處方藥物';

  @override
  String get aiChatbot => '人工智能助手';

  @override
  String get aiChatbotSubtitle => '指引和提問';

  @override
  String get discussion => '討論';

  @override
  String get discussionSubtitle => '向醫生公開提問';

  @override
  String get askQuestion => '提出問題';

  @override
  String get questionTitle => '標題';

  @override
  String get questionBody => '你的問題';

  @override
  String get postQuestion => '發佈';

  @override
  String get noDiscussions => '還沒有問題。';

  @override
  String get noDiscussionsHint => '所有人都可以看問題。只有醫生可以回覆，多於一位醫生也可以回覆。';

  @override
  String get discussionOpen => '待回覆';

  @override
  String get discussionAnswered => '已回覆';

  @override
  String get publicReply => '公開回覆';

  @override
  String get noRepliesYet => '還沒有回覆。';

  @override
  String get replyHint => '寫下建議或簡單說明';

  @override
  String get searchPosts => '搜尋帖子';

  @override
  String get noMatchingPosts => '沒有相符的帖子。';

  @override
  String get editReply => '編輯回覆';

  @override
  String get saveReply => '儲存';

  @override
  String get confirmRemoveReplyTitle => '移除這則回覆？';

  @override
  String get confirmRemoveReplyMessage => '這則回覆會被刪除。';

  @override
  String get msgOnlyReplyAuthor => '只有寫下這則回覆的醫生可以更改。';

  @override
  String get replyAction => '回覆';

  @override
  String get allComments => '全部回覆';

  @override
  String get myComments => '我的回覆';

  @override
  String get noStoredReplies => '你還沒有收藏回覆。';

  @override
  String get likeAction => '讚好';

  @override
  String get storeAction => '收藏';

  @override
  String get storedAction => '已收藏';

  @override
  String get publicDiscussions => '公開討論';

  @override
  String get myDiscussions => '我的討論';

  @override
  String get noMyDiscussions => '你還沒有發佈討論。';

  @override
  String get myResponses => '我的回覆';

  @override
  String get noMyResponses => '你還沒有回覆討論。';

  @override
  String get confirmRemovePostTitle => '移除這則帖子？';

  @override
  String get confirmRemovePostMessage => '這則帖子和回覆會被刪除。';

  @override
  String get msgOnlyPosterCanRemove => '只有發帖的人可以移除。';

  @override
  String replyCount(int count) {
    return '$count 則回覆';
  }

  @override
  String get msgOnlyPatientCanAsk => '只有病人可以發問。';

  @override
  String get msgOnlyDoctorCanReply => '只有醫生可以回覆。';

  @override
  String get msgEnterTitle => '請輸入標題。';

  @override
  String get msgTitleTooLong => '標題請少於 120 個字。';

  @override
  String get msgEnterQuestion => '請輸入問題。';

  @override
  String get msgQuestionTooLong => '問題請少於 1000 個字。';

  @override
  String get msgEnterReply => '請輸入回覆。';

  @override
  String get msgReplyTooLong => '回覆請少於 1000 個字。';

  @override
  String get msgQuestionNotFound => '找不到這個問題。';

  @override
  String get msgDiscussionFailed => '討論請求失敗。';

  @override
  String get msgDiscussionsUnread => '無法讀取討論列表。';

  @override
  String get iotHealth => '健康裝置';

  @override
  String get iotHealthSubtitle => '穿戴裝置讀數';

  @override
  String get serviceUnavailable => '這項服務尚未開放。';

  @override
  String get close => '關閉';

  @override
  String patientLine(String name) {
    return '病人：$name';
  }

  @override
  String get unknown => '未知';

  @override
  String get noPatientYet => '尚未有病人';

  @override
  String get openForPatients => '開放給病人';

  @override
  String get noAppointment => '沒有預約';

  @override
  String get noAppointmentYet => '你還沒有預約。';

  @override
  String get noAppointmentOnDay => '這一天沒有預約。';

  @override
  String get noAppointmentsYet => '尚未有預約';

  @override
  String get doctorsHaveNotPublished => '醫生尚未公布時段。';

  @override
  String get appointmentsUnavailable => '暫時無法載入預約';

  @override
  String get makeAppointment => '建立預約時段';

  @override
  String get bookAppointment => '預約看診';

  @override
  String get bookThisTime => '預約這個時段';

  @override
  String get reasonForVisit => '看診原因';

  @override
  String get enterShortReason => '請輸入簡短的看診原因。';

  @override
  String get book => '預約';

  @override
  String get openTimes => '可預約時段';

  @override
  String get doctorName => '醫生姓名';

  @override
  String get viewDoctorProfile => '查看資料';

  @override
  String get doctorProfile => '醫生資料';

  @override
  String get noDescription => '尚未填寫簡介。';

  @override
  String get allTypes => '全部科別';

  @override
  String get doctorTypeLabel => '醫生科別';

  @override
  String get sort => '排序';

  @override
  String get soonest => '最近的時間';

  @override
  String get latest => '最遠的時間';

  @override
  String get nameAz => '姓名 A–Z';

  @override
  String get nameZa => '姓名 Z–A';

  @override
  String get noOpenTimes => '暫時沒有可預約時段。醫生尚未公布時間。';

  @override
  String get noOpenTimesMatch => '沒有符合這個搜尋的時段。';

  @override
  String get calendar => '日曆';

  @override
  String get list => '列表';

  @override
  String get previousMonth => '上個月';

  @override
  String get nextMonth => '下個月';

  @override
  String get cancelSlot => '取消時段';

  @override
  String get cancelBooking => '取消預約';

  @override
  String get confirmCancelTitle => '要取消這項預約嗎？';

  @override
  String get confirmCancelSlotMessage => '病人將不能再預約這個時段。';

  @override
  String get confirmCancelVisitMessage => '這次看診會被取消。';

  @override
  String get confirmCancelBookingMessage => '這項預約會取消，時段會重新開放。';

  @override
  String get confirmRemoveTitle => '要刪除這項預約嗎？';

  @override
  String get confirmRemoveMessage => '這筆已取消的紀錄會被刪除。';

  @override
  String get remove => '刪除';

  @override
  String get keep => '保留';

  @override
  String get msgOnlyCancelled => '只有已取消的預約可以刪除。';

  @override
  String get chooseFutureTime => '請選擇一個未來的時間。';

  @override
  String get statusAvailable => '可預約';

  @override
  String get statusScheduled => '已預約';

  @override
  String get statusCancelled => '已取消';

  @override
  String get statusCompleted => '已完成';

  @override
  String get markCompleted => '標示完成';

  @override
  String get visitNote => '診症備註';

  @override
  String get visitNoteHint => '給病人的簡短備註';

  @override
  String get saveAndComplete => '儲存並完成';

  @override
  String get medicineWarning => '這種藥可能刺激腸胃，請同時配止胃藥。';

  @override
  String get confirmVisitTitle => '確認這次診症';

  @override
  String get confirmVisitBody => '按下確認後才會儲存預約。沙盒費用是港幣 200 元，可用 PayPal 沙盒付款。';

  @override
  String get payWithPaypal => '用 PayPal 付款';

  @override
  String get paymentPending => '待付款';

  @override
  String get paymentPaid => '已付款';

  @override
  String get paymentFailed => '付款失敗';

  @override
  String get noPayments => '還沒有付款紀錄。';

  @override
  String get paypalSandboxHint => '這是 PayPal 沙盒。請用沙盒的個人帳號登入。不會收取真錢。';

  @override
  String get refreshPayments => '重新整理';

  @override
  String get paymentReturnedPaid => '已收到付款。';

  @override
  String get paymentReturnedCancelled => '付款已取消。費用仍待付款。';

  @override
  String get paymentReturnedFailed => '付款失敗，可以再試一次。';

  @override
  String get msgPaymentFailed => '付款請求失敗。';

  @override
  String get msgOnlyPatientPays => '只有病人可以付款。';

  @override
  String get msgPaymentMissing => '找不到這筆付款。';

  @override
  String get msgAlreadyPaid => '這筆費用已經付了。';

  @override
  String get msgPaypalMissing => 'PayPal 尚未設定。';

  @override
  String get msgPaypalStartFailed => 'PayPal 未能開始這筆付款。';

  @override
  String get confirmAndBook => '確認預約';

  @override
  String get freeCancelNote => '這次診症在一天以後，取消是免費的。沒有收取費用。';

  @override
  String get deliveryOrders => '藥物訂單';

  @override
  String get medicineName => '藥物名稱';

  @override
  String get quantity => '數量';

  @override
  String get saveDelivery => '送出藥物';

  @override
  String get advanceDelivery => '更新運送';

  @override
  String get noDeliveryOrders => '還沒有藥物訂單。';

  @override
  String get healthTitle => '健康讀數';

  @override
  String get healthHint => '請自行輸入讀數。沒有連接穿戴裝置。';

  @override
  String get heartRate => '心率';

  @override
  String get stepsCount => '步數';

  @override
  String get bloodOxygen => '血氧';

  @override
  String get saveReading => '儲存讀數';

  @override
  String get guideTitle => '應用程式指南';

  @override
  String get guideHint => '這份指南說明如何使用應用程式，不會呼叫浸大助手。';

  @override
  String get guideAppointments => '打開預約，選擇空檔，寫下原因，然後確認。按下確認後才會儲存。';

  @override
  String get guideMeetings =>
      '醫生開始會議後，病人會立即看到該會議。病人要到預約時間前 10 分鐘才可以進入。醫生讓病人進入後，會議裡可以使用鏡頭、麥克風和聊天。';

  @override
  String get guideDelivery => '藥物由香港浸會大學送出。醫生會把訂單更新為準備中、運送中或已送達。';

  @override
  String get courseNotice => '課程專案說明';

  @override
  String get courseNoticeBody => '這是課程示範，不是診所，也不是法律協議。請勿用於真正的緊急醫療。';

  @override
  String get acceptNotice => '我明白這是課程示範。';

  @override
  String get courseNoticeRequired => '建立帳戶前，請先勾選課程說明。';

  @override
  String get actionNotices => '操作提示';

  @override
  String get actionNoticesSubtitle => '預約之後，在這部裝置上記下一行提示。';

  @override
  String get rateVisit => '為這次診症評分';

  @override
  String doctorRating(String rating) {
    return '$rating 星';
  }

  @override
  String get settings => '設定';

  @override
  String get language => '語言';

  @override
  String get languageStaysOnDevice => '語言設定只保存在這台裝置。';

  @override
  String get appearance => '外觀';

  @override
  String get darkMode => '深色模式';

  @override
  String get darkModeSubtitle => '在淺色和深色之間切換';

  @override
  String get appColor => '應用程式顏色';

  @override
  String get colorStaysOnDevice => '顏色和深色模式只保存在這台裝置。';

  @override
  String get fontSize => '字體大小';

  @override
  String get fontSizeSmall => '小';

  @override
  String get fontSizeNormal => '標準';

  @override
  String get fontSizeLarge => '大';

  @override
  String get fontSizeExtra => '特大';

  @override
  String get fontSizeStaysOnDevice => '字體大小只保存在這台裝置，並套用到每一頁。';

  @override
  String get easyMode => '簡易模式';

  @override
  String get easyModeSubtitle => '主頁、預約和分頁會少一些選項。字體大小維持不變。';

  @override
  String get account => '帳號';

  @override
  String get passwordSection => '密碼';

  @override
  String get uploadPhoto => '上傳相片';

  @override
  String get removePhoto => '移除相片';

  @override
  String get description => '簡介';

  @override
  String get saveProfile => '儲存個人資料';

  @override
  String get saving => '儲存中...';

  @override
  String get profileSaved => '個人資料已儲存。';

  @override
  String get allergies => '過敏';

  @override
  String get deliveryAddress => '配送地址';

  @override
  String get deliveryAddressHint => '藥物送到這個地址';

  @override
  String get deliveryMapHint =>
      '藥物由香港浸會大學（九龍塘）送出。藍針是公立診所，紅針是公立醫院。點一下可看名稱和開放時間。';

  @override
  String get deliveryHeadquarters => '香港浸會大學';

  @override
  String get publicClinic => '公立家庭醫學診所';

  @override
  String get publicHospital => '公立醫院或機構';

  @override
  String get openingHours => '開放時間';

  @override
  String get hoursNotListed => '醫院管理局的資料沒有列出這裡的開放時間。';

  @override
  String get accidentEmergencyYes => '急症室：有';

  @override
  String get accidentEmergencyNo => '急症室：沒有';

  @override
  String get msgDeliveryAddressTooLong => '配送地址請少於 200 個字。';

  @override
  String get addAllergyHint => '輸入一項過敏';

  @override
  String get addAllergy => '加入過敏';

  @override
  String get currentPassword => '目前密碼';

  @override
  String get newPassword => '新密碼';

  @override
  String get confirmNewPassword => '確認新密碼';

  @override
  String get changePassword => '變更密碼';

  @override
  String get updating => '更新中...';

  @override
  String get enterCurrentPassword => '請輸入目前密碼。';

  @override
  String get differentPassword => '請選擇另一個密碼。';

  @override
  String get retry => '再試一次';

  @override
  String get logOut => '登出';

  @override
  String get videoNotAvailable => '視像診症尚未開放';

  @override
  String get videoNotAvailableMessage => '你現在可以先預約時間。視像通話準備好後會在這裡開啟。';

  @override
  String get teal => '青綠色';

  @override
  String get blue => '藍色';

  @override
  String get green => '綠色';

  @override
  String get purple => '紫色';

  @override
  String get orange => '橙色';

  @override
  String get typeGeneralPractice => '全科';

  @override
  String get typeFamilyMedicine => '家庭醫學';

  @override
  String get typeInternalMedicine => '內科';

  @override
  String get typePaediatrics => '兒科';

  @override
  String get typeObstetrics => '婦產科';

  @override
  String get typeSurgery => '外科';

  @override
  String get typeOrthopaedics => '骨科';

  @override
  String get typeDermatology => '皮膚科';

  @override
  String get typePsychiatry => '精神科';

  @override
  String get typeOphthalmology => '眼科';

  @override
  String get typeOtorhinolaryngology => '耳鼻喉科';

  @override
  String get typeCardiology => '心臟科';

  @override
  String get msgUsernameOrPassword => '使用者名稱或密碼不正確。';

  @override
  String get msgCannotReach => '無法連接服務。請檢查網絡後再試。';

  @override
  String get msgUsernameUsed => '這個使用者名稱已被使用。';

  @override
  String get msgEmailUsed => '這個電郵已被使用。';

  @override
  String get msgSignInFailed => '登入失敗。請再試一次。';

  @override
  String get msgChooseRole => '請選擇病人或醫生。';

  @override
  String get msgCouldNotCreate => '無法建立帳號。';

  @override
  String get msgRequestFailed => '要求失敗。請再試一次。';

  @override
  String get msgSignInAgain => '請重新登入。';

  @override
  String get msgProfileUnread => '無法讀取個人資料。';

  @override
  String get msgAccountUnavailable => '帳號服務暫時無法使用。請稍後再試。';

  @override
  String get msgProfileFailed => '個人資料要求失敗。';

  @override
  String get msgPasswordUpdated => '密碼已更新。';

  @override
  String get msgCurrentPasswordWrong => '目前密碼不正確。';

  @override
  String get msgEnterBothPasswords => '請輸入目前密碼和新密碼。';

  @override
  String get msgDescriptionLimit => '簡介請保持在 280 字以內。';

  @override
  String get msgCouldNotSaveProfile => '無法儲存個人資料。';

  @override
  String get msgBadPhoto => '請選擇小於 512 KB 的 JPEG、PNG 或 WebP 圖片。';

  @override
  String get msgChooseDoctorTypes => '請從清單中選擇醫生科別。';

  @override
  String get msgAllergiesList => '請以清單輸入過敏。';

  @override
  String get msgAllergyCount => '過敏項目請保持在 20 項以內。';

  @override
  String get msgAllergyName => '請輸入簡短的過敏名稱。';

  @override
  String get msgAllergyLength => '每項過敏請保持在 40 字以內。';

  @override
  String get msgAppointmentUnread => '無法讀取預約清單。';

  @override
  String get msgAppointmentFailed => '預約要求失敗。';

  @override
  String get msgSlotTaken => '你在這個時間已經有時段。';

  @override
  String get msgOnlyDoctor => '只有醫生可以新增時段。';

  @override
  String get msgOnlyPatient => '只有病人可以預約時段。';

  @override
  String get msgSlotGone => '這個時段已不能預約。';

  @override
  String get msgAppointmentMissing => '找不到這項預約。';

  @override
  String get msgCannotChange => '你不能更改這項預約。';

  @override
  String get chatbotHint =>
      '由浸大 GenAI（DeepSeek Flash）驅動。僅供一般指引，不能替代醫生診斷；遇緊急情況請致電 999。';

  @override
  String get chatbotInputHint => '輸入有關應用程式或一般健康的問題...';

  @override
  String get chatbotThinking => '思考中...';

  @override
  String get chatbotEmpty => '向浸大人工智能助手提問，或點選下方常見問題。';

  @override
  String get chatbotClear => '清除對話';

  @override
  String get chatbotPromptAppointments => '怎樣預約或取消門診？';

  @override
  String get chatbotPromptMeetings => '視像會診和候診室怎樣運作？';

  @override
  String get chatbotPromptDelivery => '藥物配送怎樣運作？';

  @override
  String get msgChatbotNotConfigured => '人工智能助手尚未設定。';

  @override
  String get msgChatbotBusy => '人工智能助手目前繁忙，請稍後再試。';

  @override
  String get msgChatbotFailed => '人工智能助手暫時無法回覆。';

  @override
  String get msgChatbotEmpty => '人工智能助手沒有回傳內容。';

  @override
  String get msgChatbotRejected => '人工智能助手的憑證被拒絕。';

  @override
  String get msgEnterQuestionPrompt => '請輸入問題。';

  @override
  String get adminPanel => '管理員控制台';

  @override
  String get adminPanelSubtitle => '檢視及修改預約、帳號、藥物訂單與系統紀錄';

  @override
  String get adminCollections => '資料表';

  @override
  String get adminSearchHint => '搜尋紀錄...';

  @override
  String get adminAllStatuses => '全部';

  @override
  String get adminNoRecords => '找不到符合的紀錄。';

  @override
  String get adminReadOnly => '唯讀';

  @override
  String get adminReadOnlyNote => '電子病假紙為唯讀紀錄，不可修改或刪除。';

  @override
  String get adminSaveChanges => '儲存變更';

  @override
  String get adminSaved => '紀錄已更新。';

  @override
  String get adminDeleteRecord => '刪除紀錄';

  @override
  String get adminConfirmDelete => '確定要永久刪除此紀錄嗎？此操作無法復原。';

  @override
  String get adminDeleted => '紀錄已刪除。';

  @override
  String get adminResetPasswordHint => '留空則維持目前密碼不變';

  @override
  String get adminRecordId => '紀錄編號';

  @override
  String get adminCreatedAt => '建立時間';

  @override
  String get adminCollectionAppointments => '預約紀錄';

  @override
  String get adminCollectionUsers => '使用者帳號';

  @override
  String get adminCollectionConsultations => '視像會診';

  @override
  String get adminCollectionDeliveries => '藥物配送';

  @override
  String get adminCollectionPayments => '付款紀錄';

  @override
  String get adminCollectionDiscussions => '討論區提問';

  @override
  String get adminCollectionComments => '討論區回覆';

  @override
  String get adminCollectionSickLeave => '電子病假紙';

  @override
  String get adminCollectionHealth => '健康讀數';

  @override
  String get adminCollectionChatbot => 'AI 助手對話';

  @override
  String get msgAdminOnly => '只有管理員可以存取此頁面。';

  @override
  String get msgAdminReadOnlyCert => '電子病假紙為唯讀，不能修改或刪除。';

  @override
  String get msgAdminCannotDemoteSelf => '你不能移除自己的管理員角色。';

  @override
  String get msgAdminCannotDeleteSelf => '你不能刪除自己的帳號。';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appTitle => '远程医疗数字平台';

  @override
  String get appTagline => '把远程照护、预约和后续跟进放在同一个地方。';

  @override
  String get username => '用户名';

  @override
  String get password => '密码';

  @override
  String get email => '邮箱';

  @override
  String get confirmPassword => '确认密码';

  @override
  String get enterUsername => '请输入用户名';

  @override
  String get enterPassword => '请输入密码';

  @override
  String get enterUsernameAndPassword => '请输入用户名和密码。';

  @override
  String get enterValidEmail => '请输入有效的邮箱。';

  @override
  String get usernameRule => '请使用 3 至 40 个英文字母、数字、点、下划线或连字符。';

  @override
  String get atLeast8 => '请至少使用 8 个字符。';

  @override
  String get samePasswordTwice => '请输入两次相同的密码。';

  @override
  String get signIn => '登录';

  @override
  String get continueAs => '直接登录';

  @override
  String get createAccount => '创建账号';

  @override
  String get forgotPassword => '忘记密码？';

  @override
  String get resetPasswordTitle => '重设密码';

  @override
  String get resetPasswordHint => '输入账号的邮箱。寄出重设邮件的功能尚未接上。';

  @override
  String get sendResetLink => '发送重设链接';

  @override
  String get resetEmailNotSent => '重设邮件尚未寄出。';

  @override
  String get createAccountAction => '创建账号';

  @override
  String get creating => '创建中...';

  @override
  String get showPassword => '显示密码';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get patient => '患者';

  @override
  String get doctor => '医生';

  @override
  String get admin => '管理员';

  @override
  String welcomeBack(String name) {
    return '欢迎回来，$name';
  }

  @override
  String welcomeUser(String name) {
    return '欢迎，$name';
  }

  @override
  String get doctorDashboard => '医生主页';

  @override
  String get patientDashboard => '患者主页';

  @override
  String get adminDashboard => '管理员主页';

  @override
  String get navHome => '首页';

  @override
  String get navAppointments => '预约';

  @override
  String get navMessages => '消息';

  @override
  String get noMessages => '还没有消息。';

  @override
  String get noMessagesHint => '可以从预约向医生或患者发消息。';

  @override
  String get messageAction => '发消息';

  @override
  String get send => '发送';

  @override
  String get messageHint => '输入消息';

  @override
  String get messageSent => '已发送';

  @override
  String get messageRead => '已读';

  @override
  String get patientProfile => '患者资料';

  @override
  String get msgEnterMessage => '请输入消息。';

  @override
  String get msgMessageTooLong => '消息请保持在 500 字以内。';

  @override
  String get msgCannotMessageYourself => '不能给自己发消息。';

  @override
  String get msgPersonNotFound => '找不到这个人。';

  @override
  String get msgMessagesUnread => '无法读取消息。';

  @override
  String get msgMessageFailed => '消息请求失败。';

  @override
  String get navConsultation => '会议';

  @override
  String get navProfile => '个人资料';

  @override
  String get overview => '概览';

  @override
  String get coreServices => '主要服务';

  @override
  String get otherServices => '其他服务';

  @override
  String get nextAppointment => '下一次预约';

  @override
  String get notScheduled => '尚未安排';

  @override
  String get noActiveOrder => '没有进行中的订单';

  @override
  String get appointmentsSubtitle => '预约一次远程问诊';

  @override
  String get consultationTitle => '会议';

  @override
  String get consultationSubtitle => '主持或加入看诊';

  @override
  String get todayMeetings => '今天的看诊';

  @override
  String get joinMeetingTitle => '加入会议';

  @override
  String get roomNumber => '房号';

  @override
  String get saveRoomNumber => '保存房号';

  @override
  String get hostMeeting => '主持会议';

  @override
  String get noMeetingsToday => '今天没有已预约的看诊。';

  @override
  String get noOpenMeetings => '目前没有可以加入的会议。';

  @override
  String get joinWindowHint => '预约时间前 10 分钟起可以加入。';

  @override
  String get joinMeeting => '加入';

  @override
  String get waitingRoom => '候诊室';

  @override
  String get waitingForDoctor => '等候医生允许进入。';

  @override
  String get letThemIn => '允许进入';

  @override
  String patientWaiting(String name) {
    return '$name 正在等候';
  }

  @override
  String get inTheMeeting => '会议中';

  @override
  String meetingWith(String name) {
    return '正在与 $name 会议';
  }

  @override
  String get endMeeting => '结束会议';

  @override
  String get meetingEnded => '这场会议已结束。';

  @override
  String get meetingsRoleHint => '会议供医生和患者使用。';

  @override
  String get videoNotSent => '正在等候对方的镜头。';

  @override
  String get meetingChat => '聊天';

  @override
  String get meetingChatHint => '输入消息';

  @override
  String get sendChat => '发送';

  @override
  String get noMeetingChat => '这场会议还没有消息。';

  @override
  String get muteMic => '关闭麦克风';

  @override
  String get unmuteMic => '开启麦克风';

  @override
  String get turnCameraOff => '关闭摄像头';

  @override
  String get turnCameraOn => '开启摄像头';

  @override
  String get cameraBlocked => '请允许使用摄像头和麦克风，然后重新打开会议。';

  @override
  String get cameraBusy => '这个浏览器开不了摄像头。你仍然可以看见和听到对方。';

  @override
  String get msgNotLetIn => '医生尚未让你进入。';

  @override
  String get selectMeeting => '可加入的会议';

  @override
  String get msgOnlyDoctorHosts => '只有医生可以主持会议。';

  @override
  String get msgOnlyDoctorRoom => '只有医生可以更改房号。';

  @override
  String get msgJoinWindow => '预约时间前 10 分钟起才可以加入。';

  @override
  String get msgDoctorNotOpened => '医生尚未开启这场会议。';

  @override
  String get msgRoomNumberRule => '房号请使用 4 至 12 个英文字母或数字。';

  @override
  String get msgCannotOpenMeeting => '你不能开启这场会议。';

  @override
  String get msgMeetingFailed => '会议请求失败。';

  @override
  String get sickLeave => '病假单';

  @override
  String get sickLeaveSubtitle => '只供阅读的证明';

  @override
  String get sickLeaveDoctorHint => '选择已预约的患者，然后填写证明。发出后不能再改。';

  @override
  String get sickLeavePatientHint => '医生发出的证明只供阅读，你可以下载。';

  @override
  String get issueCertificate => '签发证明';

  @override
  String get selectAppointment => '已预约的患者';

  @override
  String get noAppointedPatients => '还没有已预约的患者。';

  @override
  String get noSickLeave => '还没有证明。';

  @override
  String get patientAddress => '患者地址';

  @override
  String get unfitFor => '不适宜';

  @override
  String get sickFrom => '由';

  @override
  String get sickUntil => '至';

  @override
  String get numberOfDays => '天数';

  @override
  String get sickness => '病情';

  @override
  String get doctorSignature => '医生签名';

  @override
  String get dateOfIssue => '签发日期';

  @override
  String get referenceNumber => '参考编号';

  @override
  String get toWhom => '敬启者：';

  @override
  String get certifyDoctor => '本人';

  @override
  String get herebyCertify => '现证明';

  @override
  String get sickCertTitle => '病假证明';

  @override
  String get downloadCertificate => '下载';

  @override
  String get licenceNumber => '执照编号';

  @override
  String get msgOnlyDoctorIssues => '只有医生可以签发证明。';

  @override
  String get msgChoosePatient => '请选择已预约的患者。';

  @override
  String get msgEnterAddress => '请输入患者地址。';

  @override
  String get msgAddressTooLong => '地址请少于 200 个字。';

  @override
  String get msgEnterUnfit => '请填写不适宜的事项。';

  @override
  String get msgUnfitTooLong => '这一行请少于 120 个字。';

  @override
  String get msgEnterSickness => '请填写病情。';

  @override
  String get msgSicknessTooLong => '病情请少于 300 个字。';

  @override
  String get msgEnterSignature => '请输入签名。';

  @override
  String get msgSignatureTooLong => '签名请少于 80 个字。';

  @override
  String get msgEnterStartDate => '请选择开始日期。';

  @override
  String get msgEnterEndDate => '请选择结束日期。';

  @override
  String get msgBadSickDates => '结束日期不可早于开始日期。';

  @override
  String get msgCertificateExists => '这次预约已经有证明。';

  @override
  String get msgAppointmentMissingSick => '找不到该预约。';

  @override
  String get msgCannotOpenCertificate => '你不能打开这张证明。';

  @override
  String get msgCertificateNotFound => '找不到这张证明。';

  @override
  String get msgSickLeaveFailed => '病假请求失败。';

  @override
  String get msgSickLeaveUnread => '无法读取病假列表。';

  @override
  String get payment => '付款';

  @override
  String get paymentSubtitle => '问诊和送药费用';

  @override
  String get medicationDelivery => '药物配送';

  @override
  String get medicationDeliverySubtitle => '追踪处方药物';

  @override
  String get aiChatbot => '人工智能助手';

  @override
  String get aiChatbotSubtitle => '指引和提问';

  @override
  String get discussion => '讨论';

  @override
  String get discussionSubtitle => '向医生公开提问';

  @override
  String get askQuestion => '提出问题';

  @override
  String get questionTitle => '标题';

  @override
  String get questionBody => '你的问题';

  @override
  String get postQuestion => '发布';

  @override
  String get noDiscussions => '还没有问题。';

  @override
  String get noDiscussionsHint => '所有人都可以看问题。只有医生可以回复，多于一位医生也可以回复。';

  @override
  String get discussionOpen => '待回复';

  @override
  String get discussionAnswered => '已回复';

  @override
  String get publicReply => '公开回复';

  @override
  String get noRepliesYet => '还没有回复。';

  @override
  String get replyHint => '写下建议或简单说明';

  @override
  String get searchPosts => '搜索帖子';

  @override
  String get noMatchingPosts => '没有相符的帖子。';

  @override
  String get editReply => '编辑回复';

  @override
  String get saveReply => '保存';

  @override
  String get confirmRemoveReplyTitle => '移除这条回复？';

  @override
  String get confirmRemoveReplyMessage => '这条回复会被删除。';

  @override
  String get msgOnlyReplyAuthor => '只有写下这条回复的医生可以更改。';

  @override
  String get replyAction => '回复';

  @override
  String get allComments => '全部回复';

  @override
  String get myComments => '我的回复';

  @override
  String get noStoredReplies => '你还没有收藏回复。';

  @override
  String get likeAction => '赞';

  @override
  String get storeAction => '收藏';

  @override
  String get storedAction => '已收藏';

  @override
  String get publicDiscussions => '公开讨论';

  @override
  String get myDiscussions => '我的讨论';

  @override
  String get noMyDiscussions => '你还没有发布讨论。';

  @override
  String get myResponses => '我的回复';

  @override
  String get noMyResponses => '你还没有回复讨论。';

  @override
  String get confirmRemovePostTitle => '移除这则帖子？';

  @override
  String get confirmRemovePostMessage => '这则帖子和回复会被删除。';

  @override
  String get msgOnlyPosterCanRemove => '只有发帖的人可以移除。';

  @override
  String replyCount(int count) {
    return '$count 条回复';
  }

  @override
  String get msgOnlyPatientCanAsk => '只有患者可以提问。';

  @override
  String get msgOnlyDoctorCanReply => '只有医生可以回复。';

  @override
  String get msgEnterTitle => '请输入标题。';

  @override
  String get msgTitleTooLong => '标题请少于 120 个字。';

  @override
  String get msgEnterQuestion => '请输入问题。';

  @override
  String get msgQuestionTooLong => '问题请少于 1000 个字。';

  @override
  String get msgEnterReply => '请输入回复。';

  @override
  String get msgReplyTooLong => '回复请少于 1000 个字。';

  @override
  String get msgQuestionNotFound => '找不到这个问题。';

  @override
  String get msgDiscussionFailed => '讨论请求失败。';

  @override
  String get msgDiscussionsUnread => '无法读取讨论列表。';

  @override
  String get iotHealth => '健康设备';

  @override
  String get iotHealthSubtitle => '穿戴设备读数';

  @override
  String get serviceUnavailable => '这项服务尚未开放。';

  @override
  String get close => '关闭';

  @override
  String patientLine(String name) {
    return '患者：$name';
  }

  @override
  String get unknown => '未知';

  @override
  String get noPatientYet => '还没有患者';

  @override
  String get openForPatients => '开放给患者';

  @override
  String get noAppointment => '没有预约';

  @override
  String get noAppointmentYet => '你还没有预约。';

  @override
  String get noAppointmentOnDay => '这一天没有预约。';

  @override
  String get noAppointmentsYet => '还没有预约';

  @override
  String get doctorsHaveNotPublished => '医生尚未公布时段。';

  @override
  String get appointmentsUnavailable => '暂时无法加载预约';

  @override
  String get makeAppointment => '创建预约时段';

  @override
  String get bookAppointment => '预约就诊';

  @override
  String get bookThisTime => '预约这个时段';

  @override
  String get reasonForVisit => '就诊原因';

  @override
  String get enterShortReason => '请输入简短的就诊原因。';

  @override
  String get book => '预约';

  @override
  String get openTimes => '可预约时段';

  @override
  String get doctorName => '医生姓名';

  @override
  String get viewDoctorProfile => '查看资料';

  @override
  String get doctorProfile => '医生资料';

  @override
  String get noDescription => '尚未填写简介。';

  @override
  String get allTypes => '全部科室';

  @override
  String get doctorTypeLabel => '医生科室';

  @override
  String get sort => '排序';

  @override
  String get soonest => '最近的时间';

  @override
  String get latest => '最远的时间';

  @override
  String get nameAz => '姓名 A–Z';

  @override
  String get nameZa => '姓名 Z–A';

  @override
  String get noOpenTimes => '暂时没有可预约时段。医生尚未公布时间。';

  @override
  String get noOpenTimesMatch => '没有符合这个搜索的时段。';

  @override
  String get calendar => '日历';

  @override
  String get list => '列表';

  @override
  String get previousMonth => '上个月';

  @override
  String get nextMonth => '下个月';

  @override
  String get cancelSlot => '取消时段';

  @override
  String get cancelBooking => '取消预约';

  @override
  String get confirmCancelTitle => '要取消这项预约吗？';

  @override
  String get confirmCancelSlotMessage => '患者将不能再预约这个时段。';

  @override
  String get confirmCancelVisitMessage => '这次问诊会被取消。';

  @override
  String get confirmCancelBookingMessage => '这项预约会取消，时段会重新开放。';

  @override
  String get confirmRemoveTitle => '要删除这项预约吗？';

  @override
  String get confirmRemoveMessage => '这笔已取消的记录会被删除。';

  @override
  String get remove => '删除';

  @override
  String get keep => '保留';

  @override
  String get msgOnlyCancelled => '只有已取消的预约可以删除。';

  @override
  String get chooseFutureTime => '请选择一个未来的时间。';

  @override
  String get statusAvailable => '可预约';

  @override
  String get statusScheduled => '已预约';

  @override
  String get statusCancelled => '已取消';

  @override
  String get statusCompleted => '已完成';

  @override
  String get markCompleted => '标示完成';

  @override
  String get visitNote => '诊症备注';

  @override
  String get visitNoteHint => '给病人的简短备注';

  @override
  String get saveAndComplete => '储存并完成';

  @override
  String get medicineWarning => '这种药可能刺激肠胃，请同时配止胃药。';

  @override
  String get confirmVisitTitle => '确认这次诊症';

  @override
  String get confirmVisitBody => '按下确认后才会储存预约。沙盒费用是港币 200 元，可用 PayPal 沙盒付款。';

  @override
  String get payWithPaypal => '用 PayPal 付款';

  @override
  String get paymentPending => '待付款';

  @override
  String get paymentPaid => '已付款';

  @override
  String get paymentFailed => '付款失败';

  @override
  String get noPayments => '还没有付款记录。';

  @override
  String get paypalSandboxHint => '这是 PayPal 沙盒。请用沙盒的个人账号登录。不会收取真钱。';

  @override
  String get refreshPayments => '刷新';

  @override
  String get paymentReturnedPaid => '已收到付款。';

  @override
  String get paymentReturnedCancelled => '付款已取消。费用仍待付款。';

  @override
  String get paymentReturnedFailed => '付款失败，可以再试一次。';

  @override
  String get msgPaymentFailed => '付款请求失败。';

  @override
  String get msgOnlyPatientPays => '只有患者可以付款。';

  @override
  String get msgPaymentMissing => '找不到这笔付款。';

  @override
  String get msgAlreadyPaid => '这笔费用已经付了。';

  @override
  String get msgPaypalMissing => 'PayPal 尚未设置。';

  @override
  String get msgPaypalStartFailed => 'PayPal 未能开始这笔付款。';

  @override
  String get confirmAndBook => '确认预约';

  @override
  String get freeCancelNote => '这次诊症在一天以后，取消是免费的。没有收取费用。';

  @override
  String get deliveryOrders => '药物订单';

  @override
  String get medicineName => '药物名称';

  @override
  String get quantity => '数量';

  @override
  String get saveDelivery => '送出药物';

  @override
  String get advanceDelivery => '更新运送';

  @override
  String get noDeliveryOrders => '还没有药物订单。';

  @override
  String get healthTitle => '健康读数';

  @override
  String get healthHint => '请自行输入读数。没有连接穿戴装置。';

  @override
  String get heartRate => '心率';

  @override
  String get stepsCount => '步数';

  @override
  String get bloodOxygen => '血氧';

  @override
  String get saveReading => '储存读数';

  @override
  String get guideTitle => '应用程序指南';

  @override
  String get guideHint => '这份指南说明如何使用应用程序，不会调用浸大助手。';

  @override
  String get guideAppointments => '打开预约，选择空档，写下原因，然后确认。按下确认后才会储存。';

  @override
  String get guideMeetings =>
      '医生开始会议后，病人会立即看到该会议。病人要到预约时间前 10 分钟才可以进入。医生让病人进入后，会议里可以使用摄像头、麦克风和聊天。';

  @override
  String get guideDelivery => '药物由香港浸会大学送出。医生会把订单更新为准备中、运送中或已送达。';

  @override
  String get courseNotice => '课程项目说明';

  @override
  String get courseNoticeBody => '这是课程示范，不是诊所，也不是法律协议。请勿用于真正的紧急医疗。';

  @override
  String get acceptNotice => '我明白这是课程示范。';

  @override
  String get courseNoticeRequired => '建立账户前，请先勾选课程说明。';

  @override
  String get actionNotices => '操作提示';

  @override
  String get actionNoticesSubtitle => '预约之后，在这部装置上记下一行提示。';

  @override
  String get rateVisit => '为这次诊症评分';

  @override
  String doctorRating(String rating) {
    return '$rating 星';
  }

  @override
  String get settings => '设置';

  @override
  String get language => '语言';

  @override
  String get languageStaysOnDevice => '语言设置只保存在这台设备。';

  @override
  String get appearance => '外观';

  @override
  String get darkMode => '深色模式';

  @override
  String get darkModeSubtitle => '在浅色和深色之间切换';

  @override
  String get appColor => '应用颜色';

  @override
  String get colorStaysOnDevice => '颜色和深色模式只保存在这台设备。';

  @override
  String get fontSize => '字体大小';

  @override
  String get fontSizeSmall => '小';

  @override
  String get fontSizeNormal => '标准';

  @override
  String get fontSizeLarge => '大';

  @override
  String get fontSizeExtra => '特大';

  @override
  String get fontSizeStaysOnDevice => '字体大小只保存在这台设备，并应用到每一页。';

  @override
  String get easyMode => '简易模式';

  @override
  String get easyModeSubtitle => '主页、预约和分页会少一些选项。字体大小维持不变。';

  @override
  String get account => '账号';

  @override
  String get passwordSection => '密码';

  @override
  String get uploadPhoto => '上传照片';

  @override
  String get removePhoto => '移除照片';

  @override
  String get description => '简介';

  @override
  String get saveProfile => '保存个人资料';

  @override
  String get saving => '保存中...';

  @override
  String get profileSaved => '个人资料已保存。';

  @override
  String get allergies => '过敏';

  @override
  String get deliveryAddress => '配送地址';

  @override
  String get deliveryAddressHint => '药物送到这个地址';

  @override
  String get deliveryMapHint =>
      '药物由香港浸会大学（九龙塘）送出。蓝针是公立诊所，红针是公立医院。点一下可看名称和开放时间。';

  @override
  String get deliveryHeadquarters => '香港浸会大学';

  @override
  String get publicClinic => '公立家庭医学诊所';

  @override
  String get publicHospital => '公立医院或机构';

  @override
  String get openingHours => '开放时间';

  @override
  String get hoursNotListed => '医院管理局的资料没有列出这里的开放时间。';

  @override
  String get accidentEmergencyYes => '急诊室：有';

  @override
  String get accidentEmergencyNo => '急诊室：没有';

  @override
  String get msgDeliveryAddressTooLong => '配送地址请少于 200 个字。';

  @override
  String get addAllergyHint => '输入一项过敏';

  @override
  String get addAllergy => '加入过敏';

  @override
  String get currentPassword => '当前密码';

  @override
  String get newPassword => '新密码';

  @override
  String get confirmNewPassword => '确认新密码';

  @override
  String get changePassword => '更改密码';

  @override
  String get updating => '更新中...';

  @override
  String get enterCurrentPassword => '请输入当前密码。';

  @override
  String get differentPassword => '请选择另一个密码。';

  @override
  String get retry => '再试一次';

  @override
  String get logOut => '退出';

  @override
  String get videoNotAvailable => '视频问诊尚未开放';

  @override
  String get videoNotAvailableMessage => '你现在可以先预约时间。视频通话准备好后会在这里打开。';

  @override
  String get teal => '青绿色';

  @override
  String get blue => '蓝色';

  @override
  String get green => '绿色';

  @override
  String get purple => '紫色';

  @override
  String get orange => '橙色';

  @override
  String get typeGeneralPractice => '全科';

  @override
  String get typeFamilyMedicine => '家庭医学';

  @override
  String get typeInternalMedicine => '内科';

  @override
  String get typePaediatrics => '儿科';

  @override
  String get typeObstetrics => '妇产科';

  @override
  String get typeSurgery => '外科';

  @override
  String get typeOrthopaedics => '骨科';

  @override
  String get typeDermatology => '皮肤科';

  @override
  String get typePsychiatry => '精神科';

  @override
  String get typeOphthalmology => '眼科';

  @override
  String get typeOtorhinolaryngology => '耳鼻喉科';

  @override
  String get typeCardiology => '心脏科';

  @override
  String get msgUsernameOrPassword => '用户名或密码不正确。';

  @override
  String get msgCannotReach => '无法连接服务。请检查网络后再试。';

  @override
  String get msgUsernameUsed => '这个用户名已被使用。';

  @override
  String get msgEmailUsed => '这个邮箱已被使用。';

  @override
  String get msgSignInFailed => '登录失败。请再试一次。';

  @override
  String get msgChooseRole => '请选择患者或医生。';

  @override
  String get msgCouldNotCreate => '无法创建账号。';

  @override
  String get msgRequestFailed => '请求失败。请再试一次。';

  @override
  String get msgSignInAgain => '请重新登录。';

  @override
  String get msgProfileUnread => '无法读取个人资料。';

  @override
  String get msgAccountUnavailable => '账号服务暂时无法使用。请稍后再试。';

  @override
  String get msgProfileFailed => '个人资料请求失败。';

  @override
  String get msgPasswordUpdated => '密码已更新。';

  @override
  String get msgCurrentPasswordWrong => '当前密码不正确。';

  @override
  String get msgEnterBothPasswords => '请输入当前密码和新密码。';

  @override
  String get msgDescriptionLimit => '简介请保持在 280 字以内。';

  @override
  String get msgCouldNotSaveProfile => '无法保存个人资料。';

  @override
  String get msgBadPhoto => '请选择小于 512 KB 的 JPEG、PNG 或 WebP 图片。';

  @override
  String get msgChooseDoctorTypes => '请从列表中选择医生科室。';

  @override
  String get msgAllergiesList => '请以列表输入过敏。';

  @override
  String get msgAllergyCount => '过敏项目请保持在 20 项以内。';

  @override
  String get msgAllergyName => '请输入简短的过敏名称。';

  @override
  String get msgAllergyLength => '每项过敏请保持在 40 字以内。';

  @override
  String get msgAppointmentUnread => '无法读取预约列表。';

  @override
  String get msgAppointmentFailed => '预约请求失败。';

  @override
  String get msgSlotTaken => '你在这个时间已经有时段。';

  @override
  String get msgOnlyDoctor => '只有医生可以新增时段。';

  @override
  String get msgOnlyPatient => '只有患者可以预约时段。';

  @override
  String get msgSlotGone => '这个时段已不能预约。';

  @override
  String get msgAppointmentMissing => '找不到这项预约。';

  @override
  String get msgCannotChange => '你不能更改这项预约。';

  @override
  String get chatbotHint =>
      '由浸大 GenAI（DeepSeek Flash）驱动。仅供一般指引，不能替代医生诊断；遇紧急情况请致电 999。';

  @override
  String get chatbotInputHint => '输入有关应用程序或一般健康的问题...';

  @override
  String get chatbotThinking => '思考中...';

  @override
  String get chatbotEmpty => '向浸大人工智能助手提问，或点选下方常见问题。';

  @override
  String get chatbotClear => '清除对话';

  @override
  String get chatbotPromptAppointments => '怎样预约或取消门诊？';

  @override
  String get chatbotPromptMeetings => '视频问诊和候诊室怎样运作？';

  @override
  String get chatbotPromptDelivery => '药物配送怎样运作？';

  @override
  String get msgChatbotNotConfigured => '人工智能助手尚未配置。';

  @override
  String get msgChatbotBusy => '人工智能助手目前繁忙，请稍后再试。';

  @override
  String get msgChatbotFailed => '人工智能助手暂时无法回复。';

  @override
  String get msgChatbotEmpty => '人工智能助手没有返回内容。';

  @override
  String get msgChatbotRejected => '人工智能助手的凭证被拒绝。';

  @override
  String get msgEnterQuestionPrompt => '请输入问题。';

  @override
  String get adminPanel => '管理员控制台';

  @override
  String get adminPanelSubtitle => '查看及修改预约、账号、药物订单与系统记录';

  @override
  String get adminCollections => '数据表';

  @override
  String get adminSearchHint => '搜索记录...';

  @override
  String get adminAllStatuses => '全部';

  @override
  String get adminNoRecords => '找不到符合的记录。';

  @override
  String get adminReadOnly => '只读';

  @override
  String get adminReadOnlyNote => '电子病假单为只读记录，不可修改或删除。';

  @override
  String get adminSaveChanges => '保存更改';

  @override
  String get adminSaved => '记录已更新。';

  @override
  String get adminDeleteRecord => '删除记录';

  @override
  String get adminConfirmDelete => '确定要永久删除此记录吗？此操作无法撤销。';

  @override
  String get adminDeleted => '记录已删除。';

  @override
  String get adminResetPasswordHint => '留空则保持当前密码不变';

  @override
  String get adminRecordId => '记录编号';

  @override
  String get adminCreatedAt => '创建时间';

  @override
  String get adminCollectionAppointments => '预约记录';

  @override
  String get adminCollectionUsers => '用户账号';

  @override
  String get adminCollectionConsultations => '视频问诊';

  @override
  String get adminCollectionDeliveries => '药物配送';

  @override
  String get adminCollectionPayments => '付款记录';

  @override
  String get adminCollectionDiscussions => '讨论区提问';

  @override
  String get adminCollectionComments => '讨论区回复';

  @override
  String get adminCollectionSickLeave => '电子病假单';

  @override
  String get adminCollectionHealth => '健康读数';

  @override
  String get adminCollectionChatbot => 'AI 助手对话';

  @override
  String get msgAdminOnly => '只有管理员可以访问此页面。';

  @override
  String get msgAdminReadOnlyCert => '电子病假单为只读，不能修改或删除。';

  @override
  String get msgAdminCannotDemoteSelf => '你不能移除自己的管理员角色。';

  @override
  String get msgAdminCannotDeleteSelf => '你不能删除自己的账号。';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => '遠距醫療數位平台';

  @override
  String get appTagline => '把遠距照護、預約和後續跟進放在同一個地方。';

  @override
  String get username => '使用者名稱';

  @override
  String get password => '密碼';

  @override
  String get email => '電郵';

  @override
  String get confirmPassword => '確認密碼';

  @override
  String get enterUsername => '請輸入使用者名稱';

  @override
  String get enterPassword => '請輸入密碼';

  @override
  String get enterUsernameAndPassword => '請輸入使用者名稱和密碼。';

  @override
  String get enterValidEmail => '請輸入有效的電郵。';

  @override
  String get usernameRule => '請使用 3 至 40 個英文字母、數字、點、底線或連字號。';

  @override
  String get atLeast8 => '請至少使用 8 個字元。';

  @override
  String get samePasswordTwice => '請輸入兩次相同的密碼。';

  @override
  String get signIn => '登入';

  @override
  String get continueAs => '直接登入';

  @override
  String get createAccount => '建立帳號';

  @override
  String get forgotPassword => '忘記密碼？';

  @override
  String get resetPasswordTitle => '重設密碼';

  @override
  String get resetPasswordHint => '輸入帳號的電郵。寄出重設電郵的功能尚未接上。';

  @override
  String get sendResetLink => '傳送重設連結';

  @override
  String get resetEmailNotSent => '重設電郵尚未寄出。';

  @override
  String get createAccountAction => '建立帳號';

  @override
  String get creating => '建立中...';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get hidePassword => '隱藏密碼';

  @override
  String get patient => '病人';

  @override
  String get doctor => '醫生';

  @override
  String get admin => '管理員';

  @override
  String welcomeBack(String name) {
    return '歡迎回來，$name';
  }

  @override
  String welcomeUser(String name) {
    return '歡迎，$name';
  }

  @override
  String get doctorDashboard => '醫生主頁';

  @override
  String get patientDashboard => '病人主頁';

  @override
  String get adminDashboard => '管理員主頁';

  @override
  String get navHome => '主頁';

  @override
  String get navAppointments => '預約';

  @override
  String get navMessages => '訊息';

  @override
  String get noMessages => '還沒有訊息。';

  @override
  String get noMessagesHint => '可以從預約向醫生或病人傳訊息。';

  @override
  String get messageAction => '傳訊息';

  @override
  String get send => '傳送';

  @override
  String get messageHint => '輸入訊息';

  @override
  String get messageSent => '已傳送';

  @override
  String get messageRead => '已讀';

  @override
  String get patientProfile => '病人資料';

  @override
  String get msgEnterMessage => '請輸入訊息。';

  @override
  String get msgMessageTooLong => '訊息請保持在 500 字以內。';

  @override
  String get msgCannotMessageYourself => '不能傳訊息給自己。';

  @override
  String get msgPersonNotFound => '找不到這個人。';

  @override
  String get msgMessagesUnread => '無法讀取訊息。';

  @override
  String get msgMessageFailed => '訊息要求失敗。';

  @override
  String get navConsultation => '會議';

  @override
  String get navProfile => '個人資料';

  @override
  String get overview => '概覽';

  @override
  String get coreServices => '主要服務';

  @override
  String get otherServices => '其他服務';

  @override
  String get nextAppointment => '下一個預約';

  @override
  String get notScheduled => '尚未安排';

  @override
  String get noActiveOrder => '沒有進行中的訂單';

  @override
  String get appointmentsSubtitle => '預約一次遠距診症';

  @override
  String get consultationTitle => '會議';

  @override
  String get consultationSubtitle => '主持或加入看診';

  @override
  String get todayMeetings => '今天的看診';

  @override
  String get joinMeetingTitle => '加入會議';

  @override
  String get roomNumber => '房號';

  @override
  String get saveRoomNumber => '儲存房號';

  @override
  String get hostMeeting => '主持會議';

  @override
  String get noMeetingsToday => '今天沒有已預約的看診。';

  @override
  String get noOpenMeetings => '目前沒有可以加入的會議。';

  @override
  String get joinWindowHint => '預約時間前 10 分鐘起可以加入。';

  @override
  String get joinMeeting => '加入';

  @override
  String get waitingRoom => '候診室';

  @override
  String get waitingForDoctor => '等候醫生允許進入。';

  @override
  String get letThemIn => '允許進入';

  @override
  String patientWaiting(String name) {
    return '$name 正在等候';
  }

  @override
  String get inTheMeeting => '會議中';

  @override
  String meetingWith(String name) {
    return '正在與 $name 會議';
  }

  @override
  String get endMeeting => '結束會議';

  @override
  String get meetingEnded => '這場會議已結束。';

  @override
  String get meetingsRoleHint => '會議供醫生和病人使用。';

  @override
  String get videoNotSent => '正在等候對方的鏡頭。';

  @override
  String get meetingChat => '聊天';

  @override
  String get meetingChatHint => '輸入訊息';

  @override
  String get sendChat => '送出';

  @override
  String get noMeetingChat => '這場會議還沒有訊息。';

  @override
  String get muteMic => '關閉麥克風';

  @override
  String get unmuteMic => '開啟麥克風';

  @override
  String get turnCameraOff => '關閉鏡頭';

  @override
  String get turnCameraOn => '開啟鏡頭';

  @override
  String get cameraBlocked => '請允許使用鏡頭和麥克風，然後重新開啟會議。';

  @override
  String get cameraBusy => '這個瀏覽器開不到鏡頭。你仍然可以看見和聽到對方。';

  @override
  String get msgNotLetIn => '醫生尚未讓你進入。';

  @override
  String get selectMeeting => '可加入的會議';

  @override
  String get msgOnlyDoctorHosts => '只有醫生可以主持會議。';

  @override
  String get msgOnlyDoctorRoom => '只有醫生可以更改房號。';

  @override
  String get msgJoinWindow => '預約時間前 10 分鐘起才可以加入。';

  @override
  String get msgDoctorNotOpened => '醫生尚未開啟這場會議。';

  @override
  String get msgRoomNumberRule => '房號請使用 4 至 12 個英文字母或數字。';

  @override
  String get msgCannotOpenMeeting => '你不能開啟這場會議。';

  @override
  String get msgMeetingFailed => '會議請求失敗。';

  @override
  String get sickLeave => '病假紙';

  @override
  String get sickLeaveSubtitle => '只供閱讀的證明';

  @override
  String get sickLeaveDoctorHint => '選擇已預約的病人，然後填寫證明。發出後不能再改。';

  @override
  String get sickLeavePatientHint => '醫生發出的證明只供閱讀，你可以下載。';

  @override
  String get issueCertificate => '簽發證明';

  @override
  String get selectAppointment => '已預約的病人';

  @override
  String get noAppointedPatients => '還沒有已預約的病人。';

  @override
  String get noSickLeave => '還沒有證明。';

  @override
  String get patientAddress => '病人地址';

  @override
  String get unfitFor => '不適宜';

  @override
  String get sickFrom => '由';

  @override
  String get sickUntil => '至';

  @override
  String get numberOfDays => '日數';

  @override
  String get sickness => '病況';

  @override
  String get doctorSignature => '醫生簽名';

  @override
  String get dateOfIssue => '簽發日期';

  @override
  String get referenceNumber => '參考編號';

  @override
  String get toWhom => '敬啟者：';

  @override
  String get certifyDoctor => '本人';

  @override
  String get herebyCertify => '現證明';

  @override
  String get sickCertTitle => '病假證明';

  @override
  String get downloadCertificate => '下載';

  @override
  String get licenceNumber => '牌照編號';

  @override
  String get msgOnlyDoctorIssues => '只有醫生可以簽發證明。';

  @override
  String get msgChoosePatient => '請選擇已預約的病人。';

  @override
  String get msgEnterAddress => '請輸入病人地址。';

  @override
  String get msgAddressTooLong => '地址請少於 200 個字。';

  @override
  String get msgEnterUnfit => '請填寫不適宜的事項。';

  @override
  String get msgUnfitTooLong => '這一行請少於 120 個字。';

  @override
  String get msgEnterSickness => '請填寫病況。';

  @override
  String get msgSicknessTooLong => '病況請少於 300 個字。';

  @override
  String get msgEnterSignature => '請輸入簽名。';

  @override
  String get msgSignatureTooLong => '簽名請少於 80 個字。';

  @override
  String get msgEnterStartDate => '請選擇開始日期。';

  @override
  String get msgEnterEndDate => '請選擇結束日期。';

  @override
  String get msgBadSickDates => '結束日期不可早於開始日期。';

  @override
  String get msgCertificateExists => '這次預約已經有證明。';

  @override
  String get msgAppointmentMissingSick => '找不到該預約。';

  @override
  String get msgCannotOpenCertificate => '你不能開啟這張證明。';

  @override
  String get msgCertificateNotFound => '找不到這張證明。';

  @override
  String get msgSickLeaveFailed => '病假請求失敗。';

  @override
  String get msgSickLeaveUnread => '無法讀取病假列表。';

  @override
  String get payment => '付款';

  @override
  String get paymentSubtitle => '診症和送藥費用';

  @override
  String get medicationDelivery => '藥物配送';

  @override
  String get medicationDeliverySubtitle => '追蹤處方藥物';

  @override
  String get aiChatbot => '人工智能助手';

  @override
  String get aiChatbotSubtitle => '指引和提問';

  @override
  String get discussion => '討論';

  @override
  String get discussionSubtitle => '向醫生公開提問';

  @override
  String get askQuestion => '提出問題';

  @override
  String get questionTitle => '標題';

  @override
  String get questionBody => '你的問題';

  @override
  String get postQuestion => '發佈';

  @override
  String get noDiscussions => '還沒有問題。';

  @override
  String get noDiscussionsHint => '所有人都可以看問題。只有醫生可以回覆，多於一位醫生也可以回覆。';

  @override
  String get discussionOpen => '待回覆';

  @override
  String get discussionAnswered => '已回覆';

  @override
  String get publicReply => '公開回覆';

  @override
  String get noRepliesYet => '還沒有回覆。';

  @override
  String get replyHint => '寫下建議或簡單說明';

  @override
  String get searchPosts => '搜尋帖子';

  @override
  String get noMatchingPosts => '沒有相符的帖子。';

  @override
  String get editReply => '編輯回覆';

  @override
  String get saveReply => '儲存';

  @override
  String get confirmRemoveReplyTitle => '移除這則回覆？';

  @override
  String get confirmRemoveReplyMessage => '這則回覆會被刪除。';

  @override
  String get msgOnlyReplyAuthor => '只有寫下這則回覆的醫生可以更改。';

  @override
  String get replyAction => '回覆';

  @override
  String get allComments => '全部回覆';

  @override
  String get myComments => '我的回覆';

  @override
  String get noStoredReplies => '你還沒有收藏回覆。';

  @override
  String get likeAction => '讚好';

  @override
  String get storeAction => '收藏';

  @override
  String get storedAction => '已收藏';

  @override
  String get publicDiscussions => '公開討論';

  @override
  String get myDiscussions => '我的討論';

  @override
  String get noMyDiscussions => '你還沒有發佈討論。';

  @override
  String get myResponses => '我的回覆';

  @override
  String get noMyResponses => '你還沒有回覆討論。';

  @override
  String get confirmRemovePostTitle => '移除這則帖子？';

  @override
  String get confirmRemovePostMessage => '這則帖子和回覆會被刪除。';

  @override
  String get msgOnlyPosterCanRemove => '只有發帖的人可以移除。';

  @override
  String replyCount(int count) {
    return '$count 則回覆';
  }

  @override
  String get msgOnlyPatientCanAsk => '只有病人可以發問。';

  @override
  String get msgOnlyDoctorCanReply => '只有醫生可以回覆。';

  @override
  String get msgEnterTitle => '請輸入標題。';

  @override
  String get msgTitleTooLong => '標題請少於 120 個字。';

  @override
  String get msgEnterQuestion => '請輸入問題。';

  @override
  String get msgQuestionTooLong => '問題請少於 1000 個字。';

  @override
  String get msgEnterReply => '請輸入回覆。';

  @override
  String get msgReplyTooLong => '回覆請少於 1000 個字。';

  @override
  String get msgQuestionNotFound => '找不到這個問題。';

  @override
  String get msgDiscussionFailed => '討論請求失敗。';

  @override
  String get msgDiscussionsUnread => '無法讀取討論列表。';

  @override
  String get iotHealth => '健康裝置';

  @override
  String get iotHealthSubtitle => '穿戴裝置讀數';

  @override
  String get serviceUnavailable => '這項服務尚未開放。';

  @override
  String get close => '關閉';

  @override
  String patientLine(String name) {
    return '病人：$name';
  }

  @override
  String get unknown => '未知';

  @override
  String get noPatientYet => '尚未有病人';

  @override
  String get openForPatients => '開放給病人';

  @override
  String get noAppointment => '沒有預約';

  @override
  String get noAppointmentYet => '你還沒有預約。';

  @override
  String get noAppointmentOnDay => '這一天沒有預約。';

  @override
  String get noAppointmentsYet => '尚未有預約';

  @override
  String get doctorsHaveNotPublished => '醫生尚未公布時段。';

  @override
  String get appointmentsUnavailable => '暫時無法載入預約';

  @override
  String get makeAppointment => '建立預約時段';

  @override
  String get bookAppointment => '預約看診';

  @override
  String get bookThisTime => '預約這個時段';

  @override
  String get reasonForVisit => '看診原因';

  @override
  String get enterShortReason => '請輸入簡短的看診原因。';

  @override
  String get book => '預約';

  @override
  String get openTimes => '可預約時段';

  @override
  String get doctorName => '醫生姓名';

  @override
  String get viewDoctorProfile => '查看資料';

  @override
  String get doctorProfile => '醫生資料';

  @override
  String get noDescription => '尚未填寫簡介。';

  @override
  String get allTypes => '全部科別';

  @override
  String get doctorTypeLabel => '醫生科別';

  @override
  String get sort => '排序';

  @override
  String get soonest => '最近的時間';

  @override
  String get latest => '最遠的時間';

  @override
  String get nameAz => '姓名 A–Z';

  @override
  String get nameZa => '姓名 Z–A';

  @override
  String get noOpenTimes => '暫時沒有可預約時段。醫生尚未公布時間。';

  @override
  String get noOpenTimesMatch => '沒有符合這個搜尋的時段。';

  @override
  String get calendar => '日曆';

  @override
  String get list => '列表';

  @override
  String get previousMonth => '上個月';

  @override
  String get nextMonth => '下個月';

  @override
  String get cancelSlot => '取消時段';

  @override
  String get cancelBooking => '取消預約';

  @override
  String get confirmCancelTitle => '要取消這項預約嗎？';

  @override
  String get confirmCancelSlotMessage => '病人將不能再預約這個時段。';

  @override
  String get confirmCancelVisitMessage => '這次看診會被取消。';

  @override
  String get confirmCancelBookingMessage => '這項預約會取消，時段會重新開放。';

  @override
  String get confirmRemoveTitle => '要刪除這項預約嗎？';

  @override
  String get confirmRemoveMessage => '這筆已取消的紀錄會被刪除。';

  @override
  String get remove => '刪除';

  @override
  String get keep => '保留';

  @override
  String get msgOnlyCancelled => '只有已取消的預約可以刪除。';

  @override
  String get chooseFutureTime => '請選擇一個未來的時間。';

  @override
  String get statusAvailable => '可預約';

  @override
  String get statusScheduled => '已預約';

  @override
  String get statusCancelled => '已取消';

  @override
  String get statusCompleted => '已完成';

  @override
  String get markCompleted => '標示完成';

  @override
  String get visitNote => '診症備註';

  @override
  String get visitNoteHint => '給病人的簡短備註';

  @override
  String get saveAndComplete => '儲存並完成';

  @override
  String get medicineWarning => '這種藥可能刺激腸胃，請同時配止胃藥。';

  @override
  String get confirmVisitTitle => '確認這次診症';

  @override
  String get confirmVisitBody => '按下確認後才會儲存預約。沙盒費用是港幣 200 元，可用 PayPal 沙盒付款。';

  @override
  String get payWithPaypal => '用 PayPal 付款';

  @override
  String get paymentPending => '待付款';

  @override
  String get paymentPaid => '已付款';

  @override
  String get paymentFailed => '付款失敗';

  @override
  String get noPayments => '還沒有付款紀錄。';

  @override
  String get paypalSandboxHint => '這是 PayPal 沙盒。請用沙盒的個人帳號登入。不會收取真錢。';

  @override
  String get refreshPayments => '重新整理';

  @override
  String get paymentReturnedPaid => '已收到付款。';

  @override
  String get paymentReturnedCancelled => '付款已取消。費用仍待付款。';

  @override
  String get paymentReturnedFailed => '付款失敗，可以再試一次。';

  @override
  String get msgPaymentFailed => '付款請求失敗。';

  @override
  String get msgOnlyPatientPays => '只有病人可以付款。';

  @override
  String get msgPaymentMissing => '找不到這筆付款。';

  @override
  String get msgAlreadyPaid => '這筆費用已經付了。';

  @override
  String get msgPaypalMissing => 'PayPal 尚未設定。';

  @override
  String get msgPaypalStartFailed => 'PayPal 未能開始這筆付款。';

  @override
  String get confirmAndBook => '確認預約';

  @override
  String get freeCancelNote => '這次診症在一天以後，取消是免費的。沒有收取費用。';

  @override
  String get deliveryOrders => '藥物訂單';

  @override
  String get medicineName => '藥物名稱';

  @override
  String get quantity => '數量';

  @override
  String get saveDelivery => '送出藥物';

  @override
  String get advanceDelivery => '更新運送';

  @override
  String get noDeliveryOrders => '還沒有藥物訂單。';

  @override
  String get healthTitle => '健康讀數';

  @override
  String get healthHint => '請自行輸入讀數。沒有連接穿戴裝置。';

  @override
  String get heartRate => '心率';

  @override
  String get stepsCount => '步數';

  @override
  String get bloodOxygen => '血氧';

  @override
  String get saveReading => '儲存讀數';

  @override
  String get guideTitle => '應用程式指南';

  @override
  String get guideHint => '這份指南說明如何使用應用程式，不會呼叫浸大助手。';

  @override
  String get guideAppointments => '打開預約，選擇空檔，寫下原因，然後確認。按下確認後才會儲存。';

  @override
  String get guideMeetings =>
      '醫生開始會議後，病人會立即看到該會議。病人要到預約時間前 10 分鐘才可以進入。醫生讓病人進入後，會議裡可以使用鏡頭、麥克風和聊天。';

  @override
  String get guideDelivery => '藥物由香港浸會大學送出。醫生會把訂單更新為準備中、運送中或已送達。';

  @override
  String get courseNotice => '課程專案說明';

  @override
  String get courseNoticeBody => '這是課程示範，不是診所，也不是法律協議。請勿用於真正的緊急醫療。';

  @override
  String get acceptNotice => '我明白這是課程示範。';

  @override
  String get courseNoticeRequired => '建立帳戶前，請先勾選課程說明。';

  @override
  String get actionNotices => '操作提示';

  @override
  String get actionNoticesSubtitle => '預約之後，在這部裝置上記下一行提示。';

  @override
  String get rateVisit => '為這次診症評分';

  @override
  String doctorRating(String rating) {
    return '$rating 星';
  }

  @override
  String get settings => '設定';

  @override
  String get language => '語言';

  @override
  String get languageStaysOnDevice => '語言設定只保存在這台裝置。';

  @override
  String get appearance => '外觀';

  @override
  String get darkMode => '深色模式';

  @override
  String get darkModeSubtitle => '在淺色和深色之間切換';

  @override
  String get appColor => '應用程式顏色';

  @override
  String get colorStaysOnDevice => '顏色和深色模式只保存在這台裝置。';

  @override
  String get fontSize => '字體大小';

  @override
  String get fontSizeSmall => '小';

  @override
  String get fontSizeNormal => '標準';

  @override
  String get fontSizeLarge => '大';

  @override
  String get fontSizeExtra => '特大';

  @override
  String get fontSizeStaysOnDevice => '字體大小只保存在這台裝置，並套用到每一頁。';

  @override
  String get easyMode => '簡易模式';

  @override
  String get easyModeSubtitle => '主頁、預約和分頁會少一些選項。字體大小維持不變。';

  @override
  String get account => '帳號';

  @override
  String get passwordSection => '密碼';

  @override
  String get uploadPhoto => '上傳相片';

  @override
  String get removePhoto => '移除相片';

  @override
  String get description => '簡介';

  @override
  String get saveProfile => '儲存個人資料';

  @override
  String get saving => '儲存中...';

  @override
  String get profileSaved => '個人資料已儲存。';

  @override
  String get allergies => '過敏';

  @override
  String get deliveryAddress => '配送地址';

  @override
  String get deliveryAddressHint => '藥物送到這個地址';

  @override
  String get deliveryMapHint =>
      '藥物由香港浸會大學（九龍塘）送出。藍針是公立診所，紅針是公立醫院。點一下可看名稱和開放時間。';

  @override
  String get deliveryHeadquarters => '香港浸會大學';

  @override
  String get publicClinic => '公立家庭醫學診所';

  @override
  String get publicHospital => '公立醫院或機構';

  @override
  String get openingHours => '開放時間';

  @override
  String get hoursNotListed => '醫院管理局的資料沒有列出這裡的開放時間。';

  @override
  String get accidentEmergencyYes => '急症室：有';

  @override
  String get accidentEmergencyNo => '急症室：沒有';

  @override
  String get msgDeliveryAddressTooLong => '配送地址請少於 200 個字。';

  @override
  String get addAllergyHint => '輸入一項過敏';

  @override
  String get addAllergy => '加入過敏';

  @override
  String get currentPassword => '目前密碼';

  @override
  String get newPassword => '新密碼';

  @override
  String get confirmNewPassword => '確認新密碼';

  @override
  String get changePassword => '變更密碼';

  @override
  String get updating => '更新中...';

  @override
  String get enterCurrentPassword => '請輸入目前密碼。';

  @override
  String get differentPassword => '請選擇另一個密碼。';

  @override
  String get retry => '再試一次';

  @override
  String get logOut => '登出';

  @override
  String get videoNotAvailable => '視像診症尚未開放';

  @override
  String get videoNotAvailableMessage => '你現在可以先預約時間。視像通話準備好後會在這裡開啟。';

  @override
  String get teal => '青綠色';

  @override
  String get blue => '藍色';

  @override
  String get green => '綠色';

  @override
  String get purple => '紫色';

  @override
  String get orange => '橙色';

  @override
  String get typeGeneralPractice => '全科';

  @override
  String get typeFamilyMedicine => '家庭醫學';

  @override
  String get typeInternalMedicine => '內科';

  @override
  String get typePaediatrics => '兒科';

  @override
  String get typeObstetrics => '婦產科';

  @override
  String get typeSurgery => '外科';

  @override
  String get typeOrthopaedics => '骨科';

  @override
  String get typeDermatology => '皮膚科';

  @override
  String get typePsychiatry => '精神科';

  @override
  String get typeOphthalmology => '眼科';

  @override
  String get typeOtorhinolaryngology => '耳鼻喉科';

  @override
  String get typeCardiology => '心臟科';

  @override
  String get msgUsernameOrPassword => '使用者名稱或密碼不正確。';

  @override
  String get msgCannotReach => '無法連接服務。請檢查網絡後再試。';

  @override
  String get msgUsernameUsed => '這個使用者名稱已被使用。';

  @override
  String get msgEmailUsed => '這個電郵已被使用。';

  @override
  String get msgSignInFailed => '登入失敗。請再試一次。';

  @override
  String get msgChooseRole => '請選擇病人或醫生。';

  @override
  String get msgCouldNotCreate => '無法建立帳號。';

  @override
  String get msgRequestFailed => '要求失敗。請再試一次。';

  @override
  String get msgSignInAgain => '請重新登入。';

  @override
  String get msgProfileUnread => '無法讀取個人資料。';

  @override
  String get msgAccountUnavailable => '帳號服務暫時無法使用。請稍後再試。';

  @override
  String get msgProfileFailed => '個人資料要求失敗。';

  @override
  String get msgPasswordUpdated => '密碼已更新。';

  @override
  String get msgCurrentPasswordWrong => '目前密碼不正確。';

  @override
  String get msgEnterBothPasswords => '請輸入目前密碼和新密碼。';

  @override
  String get msgDescriptionLimit => '簡介請保持在 280 字以內。';

  @override
  String get msgCouldNotSaveProfile => '無法儲存個人資料。';

  @override
  String get msgBadPhoto => '請選擇小於 512 KB 的 JPEG、PNG 或 WebP 圖片。';

  @override
  String get msgChooseDoctorTypes => '請從清單中選擇醫生科別。';

  @override
  String get msgAllergiesList => '請以清單輸入過敏。';

  @override
  String get msgAllergyCount => '過敏項目請保持在 20 項以內。';

  @override
  String get msgAllergyName => '請輸入簡短的過敏名稱。';

  @override
  String get msgAllergyLength => '每項過敏請保持在 40 字以內。';

  @override
  String get msgAppointmentUnread => '無法讀取預約清單。';

  @override
  String get msgAppointmentFailed => '預約要求失敗。';

  @override
  String get msgSlotTaken => '你在這個時間已經有時段。';

  @override
  String get msgOnlyDoctor => '只有醫生可以新增時段。';

  @override
  String get msgOnlyPatient => '只有病人可以預約時段。';

  @override
  String get msgSlotGone => '這個時段已不能預約。';

  @override
  String get msgAppointmentMissing => '找不到這項預約。';

  @override
  String get msgCannotChange => '你不能更改這項預約。';

  @override
  String get chatbotHint =>
      '由浸大 GenAI（DeepSeek Flash）驅動。僅供一般指引，不能替代醫生診斷；遇緊急情況請致電 999。';

  @override
  String get chatbotInputHint => '輸入有關應用程式或一般健康的問題...';

  @override
  String get chatbotThinking => '思考中...';

  @override
  String get chatbotEmpty => '向浸大人工智能助手提問，或點選下方常見問題。';

  @override
  String get chatbotClear => '清除對話';

  @override
  String get chatbotPromptAppointments => '怎樣預約或取消門診？';

  @override
  String get chatbotPromptMeetings => '視像會診和候診室怎樣運作？';

  @override
  String get chatbotPromptDelivery => '藥物配送怎樣運作？';

  @override
  String get msgChatbotNotConfigured => '人工智能助手尚未設定。';

  @override
  String get msgChatbotBusy => '人工智能助手目前繁忙，請稍後再試。';

  @override
  String get msgChatbotFailed => '人工智能助手暫時無法回覆。';

  @override
  String get msgChatbotEmpty => '人工智能助手沒有回傳內容。';

  @override
  String get msgChatbotRejected => '人工智能助手的憑證被拒絕。';

  @override
  String get msgEnterQuestionPrompt => '請輸入問題。';

  @override
  String get adminPanel => '管理員控制台';

  @override
  String get adminPanelSubtitle => '檢視及修改預約、帳號、藥物訂單與系統紀錄';

  @override
  String get adminCollections => '資料表';

  @override
  String get adminSearchHint => '搜尋紀錄...';

  @override
  String get adminAllStatuses => '全部';

  @override
  String get adminNoRecords => '找不到符合的紀錄。';

  @override
  String get adminReadOnly => '唯讀';

  @override
  String get adminReadOnlyNote => '電子病假紙為唯讀紀錄，不可修改或刪除。';

  @override
  String get adminSaveChanges => '儲存變更';

  @override
  String get adminSaved => '紀錄已更新。';

  @override
  String get adminDeleteRecord => '刪除紀錄';

  @override
  String get adminConfirmDelete => '確定要永久刪除此紀錄嗎？此操作無法復原。';

  @override
  String get adminDeleted => '紀錄已刪除。';

  @override
  String get adminResetPasswordHint => '留空則維持目前密碼不變';

  @override
  String get adminRecordId => '紀錄編號';

  @override
  String get adminCreatedAt => '建立時間';

  @override
  String get adminCollectionAppointments => '預約紀錄';

  @override
  String get adminCollectionUsers => '使用者帳號';

  @override
  String get adminCollectionConsultations => '視像會診';

  @override
  String get adminCollectionDeliveries => '藥物配送';

  @override
  String get adminCollectionPayments => '付款紀錄';

  @override
  String get adminCollectionDiscussions => '討論區提問';

  @override
  String get adminCollectionComments => '討論區回覆';

  @override
  String get adminCollectionSickLeave => '電子病假紙';

  @override
  String get adminCollectionHealth => '健康讀數';

  @override
  String get adminCollectionChatbot => 'AI 助手對話';

  @override
  String get msgAdminOnly => '只有管理員可以存取此頁面。';

  @override
  String get msgAdminReadOnlyCert => '電子病假紙為唯讀，不能修改或刪除。';

  @override
  String get msgAdminCannotDemoteSelf => '你不能移除自己的管理員角色。';

  @override
  String get msgAdminCannotDeleteSelf => '你不能刪除自己的帳號。';
}
