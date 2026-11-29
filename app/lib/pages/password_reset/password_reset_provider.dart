String resetConfirmationPath(String email) =>
    '/sent?email=${Uri.encodeQueryComponent(email)}';
