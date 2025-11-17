import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:of8_rest_api_in_flutter/models/products_model.dart';
import '../utilities/urls.dart';

class ProductController {

  List<Data>products = [];
   bool isLoading = true;
   ProductModel model = ProductModel();

  Future<void> fetchProducts() async{

    final response  = await http.get(Uri.parse(Urls.readProduct));

    if(response.statusCode == 200) {

      isLoading = false;

      final data = jsonDecode(response.body);

      model = ProductModel.fromJson(data);

      products = model.data!;

    } else {
      throw Exception('Failed to load products');
    }

  }

  Future<bool> deleteProduct(String productId) async {

    final response = await http.get(Uri.parse(Urls.deleteProduct(productId)));


    if(response.statusCode == 200) {

      return true;

    } else {

      return false;

    }

  }

  Future<bool> createProduct (Data data) async {

    final response = await http.post(Uri.parse(Urls.createProduct),

      headers: {
      'Content-Type': 'application/json',
      },

        /// We could use jsonEncode(data.toJson()) to automatically assign values to json keys
        /// if data.toJson() matches with the API
      body: jsonEncode(
        {
          "ProductName": data.productName,
          "ProductCode" : DateTime.now().microsecondsSinceEpoch.toInt(),
          "Img" : data.img,
          "Qty" : data.qty,
          "UnitPrice" : data.unitPrice,
          'TotalPrice' : data.totalPrice
        }
      )

    );

    if(response.statusCode == 200) {

      return true;

    } else {

      return false;

    }

  }

  Future<bool> updateProduct(String? id , Data data) async {

    final response = await http.post(Uri.parse(Urls.updateProduct(id!)),

        headers: {
        'Content-Type': 'application/json'
        },

        body: jsonEncode(
            {
              'ProductName': data.productName,
              'Img' : data.img,
              'Qty' : data.qty,
              'UnitPrice': data.unitPrice,
              'TotalPrice' : data.totalPrice,

            }
        )

    );

    if(response.statusCode == 200) {

      return true;

    } else {

      return false;

    }

  }

}