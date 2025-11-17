import 'package:flutter/material.dart';
import 'package:of8_rest_api_in_flutter/utilities/show_dialog.dart';

import '../controller/product_controller.dart';

class APICall extends StatefulWidget {
  
  const APICall ({super.key});
  
  @override
  State<APICall> createState() => _APICallState();

}

class _APICallState extends State<APICall> {

  ProductController productController = ProductController();


  Future<void> fetchData () async {

    await productController.fetchProducts();

    if(!mounted) return;

    setState(() {});

  }


  @override
  void initState() {
    super.initState();
    fetchData();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('API Call '),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      
      body: productController.isLoading ? Center(child: CircularProgressIndicator()) : GridView.builder(
        shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
            childAspectRatio: 0.8,

          ),
          padding: EdgeInsets.all(8.0),
          itemCount: productController.products.length,
          itemBuilder: (context, index) {
            final item = productController.products[index];
            return
            Card(
              elevation: 5,
              color: Colors.white70,
              child: SizedBox(
                height: 100,
                width: 100,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    SizedBox(height: 5),
                    SizedBox(
                      height: 80,
                      width: 80,
                      child: Image.network(item.img.toString()),
                    ),
                    Text(item.productName ?? 'Loading',
                      style: const TextStyle(fontSize: 19,
                          color: Colors.black,
                          fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text('Price\$${item.unitPrice} QTY: ${item.qty} ',),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(onPressed: () {

                          showDialog(context: context,
                              builder: (context) =>
                                  ProductDialog(
                                      isEdit: true,
                                      productController: productController,
                                      existingProduct: item,
                                      fetchProductsData: fetchData)

                          );

                        }, icon: Icon(Icons.edit), color: Colors.orange),
                        SizedBox(width: 10),
                        IconButton(
                            onPressed: () async {
                              await productController.deleteProduct(item.sId.toString()).then((value) async {
                                if (value) {

                                  await fetchData();

                                  if(!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Product Deleted')),
                                  );

                                } else {
                                if(!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Product Not Deleted')),
                                );

                                }

                              });
                            },
                            icon: Icon(Icons.delete), color: Colors.red),
                      ],
                    )

                  ],
                ),
              ),
            );
          }
      ),

        floatingActionButton: FloatingActionButton(
          onPressed: () async {

            showDialog(context: context, builder: (context) {
              return ProductDialog(isEdit: false, productController: productController, fetchProductsData: fetchData);
             });//.then( (value) async {
            //     await fetchData();
            //   }
            // );


          },
          child: Icon(Icons.add),
        )

    );
  }
  
}