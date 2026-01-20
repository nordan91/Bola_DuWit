part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const splash = _Paths.splash;
  static const home = _Paths.home;
  static const login = _Paths.login;
  static const register = _Paths.register;
  static const productDetail = _Paths.productDetail;
  static const storeDetail = _Paths.storeDetail;
  static const addProduct = _Paths.addProduct;
  static const editProduct = _Paths.editProduct;
  static const forgotPassword = _Paths.forgotPassword;
  static const editProfile = _Paths.editProfile;
  static const about = _Paths.about;
  static const helpCenter = _Paths.helpCenter;
  static const search = _Paths.search;
  static const chatbot = _Paths.chatbot;
  static const storeProfile = _Paths.storeProfile;
  static const cart = _Paths.cart;
  static const favorites = _Paths.favorites;
  static const checkout = _Paths.checkout;
  static const transactionDetail = _Paths.transactionDetail;
  static const umkmOrderDetail = _Paths.umkmOrderDetail;
  static const addresses = _Paths.addresses;
  static const addressForm = _Paths.addressForm;
  static const umkmChatbot = _Paths.umkmChatbot;
}

abstract class _Paths {
  _Paths._();
  static const splash = '/splash';
  static const home = '/home';
  static const login = '/login';
  static const register = '/register';
  static const productDetail = '/product-detail';
  static const storeDetail = '/store-detail';
  static const addProduct = '/add-product';
  static const editProduct = '/edit-product';
  static const forgotPassword = '/forgot-password';
  static const editProfile = '/edit-profile';
  static const about = '/about';
  static const helpCenter = '/help-center';
  static const search = '/search';
  static const chatbot = '/chatbot';
  static const storeProfile = '/store-profile';
  static const cart = '/cart';
  static const favorites = '/favorites';
  static const checkout = '/checkout';
  static const transactionDetail = '/transaction-detail';
  static const umkmOrderDetail = '/umkm-order-detail';
  static const addresses = '/addresses';
  static const addressForm = '/address-form';
  static const umkmChatbot = '/umkm-chatbot';
}
