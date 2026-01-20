import 'package:get/get.dart';

import 'package:bola_duwit/app/modules/about/views/about_view.dart';
import 'package:bola_duwit/app/modules/add_product/bindings/add_product_binding.dart';
import 'package:bola_duwit/app/modules/add_product/views/add_product_view.dart';
import 'package:bola_duwit/app/modules/edit_product/bindings/edit_product_binding.dart';
import 'package:bola_duwit/app/modules/edit_product/views/edit_product_view.dart';
import 'package:bola_duwit/app/modules/edit_profile/bindings/edit_profile_binding.dart';
import 'package:bola_duwit/app/modules/edit_profile/views/edit_profile_view.dart';
import 'package:bola_duwit/app/modules/forgot_password/bindings/forgot_password_binding.dart';
import 'package:bola_duwit/app/modules/forgot_password/views/forgot_password_view.dart';
import 'package:bola_duwit/app/modules/help_center/views/help_center_view.dart';
import 'package:bola_duwit/app/modules/home/bindings/home_binding.dart';
import 'package:bola_duwit/app/modules/home/views/home_view.dart';
import 'package:bola_duwit/app/modules/login/bindings/login_binding.dart';
import 'package:bola_duwit/app/modules/login/views/login_view.dart';
import 'package:bola_duwit/app/modules/product_detail/bindings/product_detail_binding.dart';
import 'package:bola_duwit/app/modules/product_detail/views/product_detail_view.dart';
import 'package:bola_duwit/app/modules/register/bindings/register_binding.dart';
import 'package:bola_duwit/app/modules/register/views/register_view.dart';
import 'package:bola_duwit/app/modules/splash/bindings/splash_binding.dart';
import 'package:bola_duwit/app/modules/chatbot/bindings/chatbot_binding.dart';
import 'package:bola_duwit/app/modules/chatbot/views/chatbot_view.dart';
import 'package:bola_duwit/app/modules/search/bindings/search_binding.dart';
import 'package:bola_duwit/app/modules/search/views/search_view.dart';
import 'package:bola_duwit/app/modules/splash/views/splash_view.dart';
import 'package:bola_duwit/app/modules/store_detail/bindings/store_detail_binding.dart';
import 'package:bola_duwit/app/modules/store_detail/views/store_detail_view.dart';
import 'package:bola_duwit/app/modules/store_profile/bindings/store_profile_binding.dart';
import 'package:bola_duwit/app/modules/store_profile/views/store_profile_view.dart';
import 'package:bola_duwit/app/modules/cart/bindings/cart_binding.dart';
import 'package:bola_duwit/app/modules/cart/views/cart_view.dart';
import 'package:bola_duwit/app/modules/favorites/bindings/favorites_binding.dart';
import 'package:bola_duwit/app/modules/favorites/views/favorites_view.dart';
import 'package:bola_duwit/app/modules/checkout/bindings/checkout_binding.dart';
import 'package:bola_duwit/app/modules/checkout/views/checkout_view.dart';
import 'package:bola_duwit/app/modules/transaction_detail/bindings/transaction_detail_binding.dart';
import 'package:bola_duwit/app/modules/transaction_detail/views/transaction_detail_view.dart';
import 'package:bola_duwit/app/modules/umkm_order_detail/bindings/umkm_order_detail_binding.dart';
import 'package:bola_duwit/app/modules/umkm_order_detail/views/umkm_order_detail_view.dart';
import 'package:bola_duwit/app/modules/address/bindings/address_binding.dart';
import 'package:bola_duwit/app/modules/address/views/address_list_view.dart';
import 'package:bola_duwit/app/modules/address/views/address_form_view.dart';
import 'package:bola_duwit/app/modules/umkm_chatbot/bindings/umkm_chatbot_binding.dart';
import 'package:bola_duwit/app/modules/umkm_chatbot/views/umkm_chatbot_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = Routes.splash;

  static final routes = [
    GetPage(
        name: _Paths.splash,
        page: () => const SplashView(),
        binding: SplashBinding()),
    GetPage(
        name: _Paths.home,
        page: () => const HomeView(),
        binding: HomeBinding()),
    GetPage(
        name: _Paths.login,
        page: () => const LoginView(),
        binding: LoginBinding()),
    GetPage(
        name: _Paths.register,
        page: () => const RegisterView(),
        binding: RegisterBinding()),
    GetPage(
        name: _Paths.productDetail,
        page: () => const ProductDetailView(),
        binding: ProductDetailBinding(),
        transition: Transition.cupertino),
    GetPage(
        name: _Paths.storeDetail,
        page: () => const StoreDetailView(),
        binding: StoreDetailBinding(),
        transition: Transition.cupertino),
    GetPage(
        name: _Paths.addProduct,
        page: () => const AddProductView(),
        binding: AddProductBinding()),
    GetPage(
        name: _Paths.editProduct,
        page: () => const EditProductView(),
        binding: EditProductBinding()),
    GetPage(
        name: _Paths.forgotPassword,
        page: () => const ForgotPasswordView(),
        binding: ForgotPasswordBinding()),
    GetPage(
        name: _Paths.editProfile,
        page: () => const EditProfileView(),
        binding: EditProfileBinding()),
    GetPage(name: _Paths.about, page: () => const AboutView()),
    GetPage(name: _Paths.helpCenter, page: () => const HelpCenterView()),
    GetPage(
        name: _Paths.search,
        page: () => const SearchView(),
        binding: SearchBinding()),
    GetPage(
        name: _Paths.chatbot,
        page: () => const ChatbotView(),
        binding: ChatbotBinding()),
    GetPage(
        name: _Paths.storeProfile,
        page: () => const StoreProfileView(),
        binding: StoreProfileBinding()),
    GetPage(
        name: _Paths.cart,
        page: () => const CartView(),
        binding: CartBinding()),
    GetPage(
      name: _Paths.favorites,
      page: () => const FavoritesView(),
      binding: FavoritesBinding(),
    ),
    GetPage(
      name: _Paths.checkout,
      page: () => const CheckoutView(),
      binding: CheckoutBinding(),
    ),
    GetPage(
      name: _Paths.transactionDetail,
      page: () => const TransactionDetailView(),
      binding: TransactionDetailBinding(),
    ),
    GetPage(
      name: _Paths.umkmOrderDetail,
      page: () => const UmkmOrderDetailView(),
      binding: UmkmOrderDetailBinding(),
    ),
    GetPage(
      name: _Paths.addresses,
      page: () => const AddressListView(),
      binding: AddressBinding(),
    ),
    GetPage(
      name: _Paths.addressForm,
      page: () => const AddressFormView(),
      binding: AddressBinding(),
    ),
    GetPage(
      name: _Paths.umkmChatbot,
      page: () => const UmkmChatbotView(),
      binding: UmkmChatbotBinding(),
    ),
  ];
}
