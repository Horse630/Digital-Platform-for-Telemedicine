/// Address of this website, used when PayPal sends the browser back.
///
/// Widget tests and desktop builds may not have an http origin. Those
/// builds leave the value empty and the API keeps its own return page.
String appReturnUrl() {
  final base = Uri.base;
  if (base.scheme == 'http' || base.scheme == 'https') {
    return base.origin;
  }
  return '';
}

/// Result written by the PayPal return route: paid, cancelled, or failed.
String? paymentReturnStatus() {
  final value = Uri.base.queryParameters['payment'];
  if (value == 'paid' || value == 'cancelled' || value == 'failed') {
    return value;
  }
  return null;
}
