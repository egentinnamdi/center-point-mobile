import 'package:center_point_mobile/app.dart';
import 'package:center_point_mobile/core/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'Full Individual flow: ONB-01..05 -> IND-01..05 -> PND-01..05 -> APP-01',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const CenterPointApp(
        stubLatency: Duration.zero,
        splashAutoNavigateDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    // ONB-01 -> ONB-02 -> ONB-03 -> ONB-04 -> ONB-05
    await tester.tap(find.text('Your money, at the centre.'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    for (final d in ['4', '8', '2', '9', '5', '0']) {
      await tester.tap(find.byKey(Key('keypad_digit_$d')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('Verify'));
    await tester.pumpAndSettle();

    // IND-01 -> IND-02 -> IND-03 -> IND-04 -> IND-05
    expect(find.text('Tell us about you'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Verify your identity'), findsOneWidget);
    await tester.tap(find.byKey(const Key('id_toggle_bvn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('id_toggle_nin')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Take a selfie'), findsOneWidget);
    await tester.tap(find.text('Take selfie'));
    await tester.pumpAndSettle();

    expect(find.text('Create your transaction PIN'), findsOneWidget);
    for (final d in ['1', '2', '3', '4']) {
      await tester.tap(find.byKey(Key('keypad_digit_$d')));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('You’re in, Adaeze! 🎉'), findsOneWidget);
    expect(find.text('9012 345 678'), findsOneWidget);
    await tester.tap(find.text('Go to home'));
    await tester.pumpAndSettle();

    // PND-01 -> PND-02 (sheet) -> PND-03 -> PND-04 & PND-05 -> APP-01
    expect(find.text('₦25,000.00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pnd_action_send')));
    await tester.pumpAndSettle();

    expect(find.text('Transfers unlock after approval'), findsOneWidget);
    await tester.tap(find.text('Check verification status'));
    await tester.pumpAndSettle();

    expect(find.text('Almost there'), findsOneWidget);
    await tester.tap(find.byKey(const Key('preview_pnd_action_needed')));
    await tester.pumpAndSettle();
    expect(find.text('We need one more thing'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cp_header_back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('preview_pnd_approved')));
    await tester.pumpAndSettle();
    expect(find.text('You’re fully verified!'), findsOneWidget);

    await tester.tap(find.text('Start sending money'));
    await tester.pumpAndSettle();
    expect(find.text('₦184,250.00'), findsOneWidget);
    expect(find.text('Invite friends, earn ₦500'), findsOneWidget);
  });

  testWidgets(
      'Full Business KYB flow: BUS-01 -> BUS-02 -> BUS-03 -> BUS-04 -> BUS-05 -> PND-01',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const CenterPointApp(
        stubLatency: Duration.zero,
        initialLocation: AppRoutes.busDetails,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tell us about your business'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Where is the business?'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Who runs the business?'), findsOneWidget);
    expect(find.text('Chinedu Okafor'), findsOneWidget);
    expect(find.text('Ngozi Okafor'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Upload business documents'), findsOneWidget);
    await tester.tap(find.text('CAC Status Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Check and submit'), findsOneWidget);
    await tester.tap(find.text('Submit for review'));
    await tester.pumpAndSettle();

    expect(find.text('₦25,000.00'), findsOneWidget);
  });

  testWidgets(
      'Phase 3 Core Banking: Transfer flow APP-01 -> APP-02 -> APP-03 -> APP-04 -> APP-05 -> APP-01',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const CenterPointApp(
        stubLatency: Duration.zero,
        initialLocation: AppRoutes.appHome,
      ),
    );
    await tester.pumpAndSettle();

    // APP-01 balance & eye toggle
    expect(find.text('₦184,250.00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home_toggle_balance_eye')));
    await tester.pumpAndSettle();
    expect(find.text('₦••••••••'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home_toggle_balance_eye')));
    await tester.pumpAndSettle();

    // APP-01 -> APP-02 Send Recipient
    await tester.tap(find.byKey(const Key('qa_send')));
    await tester.pumpAndSettle();
    expect(find.text('Send money'), findsOneWidget);
    expect(find.text('CHINEDU EMEKA OKAFOR'), findsOneWidget);

    await tester.tap(find.byKey(const Key('send_recipient_continue_btn')));
    await tester.pumpAndSettle();

    // APP-03 Enter Amount -> APP-04 Confirm & PIN Sheet
    expect(find.text('Enter amount'), findsOneWidget);
    expect(find.text('₦15,000'), findsOneWidget);
    await tester.tap(find.byKey(const Key('send_amount_continue_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Confirm transfer'), findsOneWidget);
    expect(find.text('₦15,010.00'), findsOneWidget);

    // Authorize via Face ID shortcut -> APP-05 Transfer Successful
    await tester.tap(find.byKey(const Key('confirm_transfer_face_id_btn')));
    await tester.pumpAndSettle();

    expect(find.text('₦15,000 sent!'), findsOneWidget);
    expect(find.text('CP-2610-8812-4471'), findsOneWidget);

    await tester.tap(find.byKey(const Key('transfer_success_done_btn')));
    await tester.pumpAndSettle();

    // Balance debited by ₦15,010.00 -> ₦169,240.00
    expect(find.text('₦169,240.00'), findsOneWidget);
  });

  testWidgets(
      'Phase 3 Core Banking: 5-tab Shell, Bills (APP-06..08), History (APP-09..10), Add Money (APP-12), Alerts (APP-15)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const CenterPointApp(
        stubLatency: Duration.zero,
        initialLocation: AppRoutes.appHome,
      ),
    );
    await tester.pumpAndSettle();

    // APP-15 Notifications
    await tester.tap(find.byKey(const Key('home_notifications_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('You received ₦150,000'), findsOneWidget);
    await tester.tap(find.byKey(const Key('notifications_mark_all_read')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cp_header_back')));
    await tester.pumpAndSettle();

    // APP-12 Add Money
    await tester.tap(find.byKey(const Key('qa_add_money')));
    await tester.pumpAndSettle();
    expect(find.text('Add money'), findsOneWidget);
    expect(find.text('9 Payment Service Bank (9PSB)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cp_header_back')));
    await tester.pumpAndSettle();

    // Tab 1: APP-11 Payments Hub -> APP-06 Buy Airtime -> APP-10 Details
    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();
    expect(find.text('SEND MONEY'), findsOneWidget);

    await tester.tap(find.byKey(const Key('hub_airtime')));
    await tester.pumpAndSettle();
    expect(find.text('Earn 2% cashback on every airtime purchase'), findsOneWidget);
    await tester.tap(find.byKey(const Key('buy_airtime_submit_btn')));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cp_header_back')));
    await tester.pumpAndSettle();

    // APP-07 Buy Data
    await tester.tap(find.byKey(const Key('hub_data')));
    await tester.pumpAndSettle();
    expect(find.text('Data bundles'), findsOneWidget);
    expect(find.text('Buy 6GB for ₦2,500'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cp_header_back')));
    await tester.pumpAndSettle();

    // APP-08 Pay Electricity
    await tester.tap(find.byKey(const Key('hub_electricity')));
    await tester.pumpAndSettle();
    expect(find.text('Ikeja Electric (IKEDC)'), findsOneWidget);
    expect(find.text('ADAEZE NWOSU'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cp_header_back')));
    await tester.pumpAndSettle();

    // Tab 2: APP-09 History -> Filter -> APP-10 Details
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Transactions'), findsOneWidget);
    final billsFilter = find.byKey(const Key('history_filter_bills'));
    await tester.ensureVisible(billsFilter);
    await tester.pumpAndSettle();
    await tester.tap(billsFilter);
    await tester.pumpAndSettle();
    expect(find.text('Ikeja Electric'), findsOneWidget);
    expect(find.text('Okafor Ventures Ltd'), findsNothing);

    // Tab 3: APP-13 Cards Waitlist
    await tester.tap(find.text('Cards'));
    await tester.pumpAndSettle();
    expect(find.text('Your Center Point card is on the way'), findsOneWidget);
    final waitlistBtn = find.byKey(const Key('cards_join_waitlist_btn'));
    await tester.ensureVisible(waitlistBtn);
    await tester.pumpAndSettle();
    await tester.tap(waitlistBtn);
    await tester.pumpAndSettle();
    expect(find.text('You\'re on the waitlist ✓'), findsOneWidget);

    // Tab 4: APP-14 Profile & Settings
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Tier 2 · Verified'), findsOneWidget);
    expect(find.text('Open a business account'), findsOneWidget);
  });

  testWidgets(
      'Phase 4 Business Suite: BIZ-01 -> BIZ-02 (Team) -> BIZ-03 (Bulk) -> BIZ-04 (Approvals) -> BIZ-05 (Statements) -> Switcher',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const CenterPointApp(
        stubLatency: Duration.zero,
        initialLocation: AppRoutes.bizHome,
      ),
    );
    await tester.pumpAndSettle();

    // BIZ-01 Business Home
    expect(find.text('Okafor Ventures Ltd'), findsOneWidget);
    expect(find.text('₦4,862,300.00'), findsOneWidget);
    expect(find.text('₦1,284,500'), findsOneWidget);

    // BIZ-02 Team & Roles
    final teamLink = find.byKey(const Key('biz_link_team'));
    await tester.ensureVisible(teamLink);
    await tester.pumpAndSettle();
    await tester.tap(teamLink);
    await tester.pumpAndSettle();
    expect(find.text('4 members'), findsOneWidget);
    expect(find.text('Chinedu Okafor'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cp_header_back')));
    await tester.pumpAndSettle();

    // BIZ-03 Bulk Transfer -> Submit -> BIZ-04 Approvals
    final bulkQa = find.byKey(const Key('biz_qa_bulk'));
    await tester.ensureVisible(bulkQa);
    await tester.pumpAndSettle();
    await tester.tap(bulkQa);
    await tester.pumpAndSettle();
    expect(find.text('salaries_oct_2026.csv'), findsOneWidget);
    expect(find.text('₦1,650,120'), findsOneWidget);
    await tester.tap(find.byKey(const Key('biz_bulk_submit_btn')));
    await tester.pumpAndSettle();

    // Landed on BIZ-04 Approvals (now 4 pending!)
    expect(find.text('Approvals'), findsOneWidget);
    expect(find.text('Pending (4)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('approval_approve_apr_1')));
    await tester.pumpAndSettle();
    expect(find.text('Pending (3)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('biz_approval_tab_approved')));
    await tester.pumpAndSettle();
    expect(find.text('October salaries'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cp_header_back')));
    await tester.pumpAndSettle();

    // BIZ-05 Statements
    final statementsLink = find.byKey(const Key('biz_link_statements'));
    await tester.ensureVisible(statementsLink);
    await tester.pumpAndSettle();
    await tester.tap(statementsLink);
    await tester.pumpAndSettle();
    expect(find.text('Custom statement'), findsOneWidget);
    await tester.tap(find.byKey(const Key('statement_format_csv')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('biz_generate_statement_btn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cp_header_back')));
    await tester.pumpAndSettle();

    // Switch back to Personal Banking (`APP-01`)
    final switcher = find.byKey(const Key('biz_account_switcher'));
    await tester.ensureVisible(switcher);
    await tester.pumpAndSettle();
    await tester.tap(switcher);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('switcher_personal_account')));
    await tester.pumpAndSettle();
    expect(find.text('₦184,250.00'), findsOneWidget);
  });
}
