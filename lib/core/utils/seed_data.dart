import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class SeedData {
  static Future<void> populateFirestore() async {
    final firestore = FirebaseFirestore.instance;

    // Check if data already exists
    final restaurantsSnapshot =
        await firestore.collection('restaurants').limit(1).get();
    if (restaurantsSnapshot.docs.isNotEmpty) {
      if (kDebugMode) {
        print('⚠️ Data already exists! ');
      }
      return;
    }

    if (kDebugMode) {
      print('🌱 Populating Firestore with sample data...');
    }

    try {
      // Add Restaurants
      final restaurants = [
        {
          'name': 'Pizza Palace',
          'logoUrl':
              'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=400',
          'bannerUrl':
              'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
          'etaMins': 30,
          'rating': 4.5,
          'deliveryFee': 2.99,
          'isOpen': true,
          'category': 'Italian',
          'description': 'Authentic Italian pizzas with fresh ingredients',
          'tags': ['Pizza', 'Italian', 'Fast Food'],
        },
        {
          'name': 'Burger King',
          'logoUrl':
              'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
          'bannerUrl':
              'https://images.unsplash.com/photo-1568901346375-23c9450c58cd? w=800',
          'etaMins': 25,
          'rating': 4.3,
          'deliveryFee': 1.99,
          'isOpen': true,
          'category': 'Fast Food',
          'description': 'Juicy burgers and crispy fries',
          'tags': ['Burgers', 'Fast Food', 'American'],
        },
        {
          'name': 'Sushi House',
          'logoUrl':
              'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=400',
          'bannerUrl':
              'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351? w=800',
          'etaMins': 40,
          'rating': 4.7,
          'deliveryFee': 3.99,
          'isOpen': true,
          'category': 'Japanese',
          'description': 'Fresh sushi and traditional Japanese cuisine',
          'tags': ['Sushi', 'Japanese', 'Seafood'],
        },
        {
          'name': 'Taco Fiesta',
          'logoUrl':
              'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=400',
          'bannerUrl':
              'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=800',
          'etaMins': 20,
          'rating': 4.4,
          'deliveryFee': 1.49,
          'isOpen': true,
          'category': 'Mexican',
          'description': 'Authentic Mexican tacos and burritos',
          'tags': ['Mexican', 'Tacos', 'Spicy'],
        },
        {
          'name': 'Pasta Paradise',
          'logoUrl':
              'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=400',
          'bannerUrl':
              'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?w=800',
          'etaMins': 35,
          'rating': 4.6,
          'deliveryFee': 2.49,
          'isOpen': true,
          'category': 'Italian',
          'description': 'Homemade pasta with classic Italian sauces',
          'tags': ['Pasta', 'Italian', 'Homemade'],
        },
      ];

      // Add restaurants and store IDs
      final restaurantIds = <String>[];
      for (var i = 0; i < restaurants.length; i++) {
        final docRef =
            await firestore.collection('restaurants').add(restaurants[i]);
        restaurantIds.add(docRef.id);
        if (kDebugMode) {
          print('✅ Added restaurant: ${restaurants[i]['name']}');
        }
      }

      // Add Menu Items
      final menuItems = [
        // Pizza Palace Items
        {
          'restaurantId': restaurantIds[0],
          'name': 'Margherita Pizza',
          'description':
              'Classic pizza with tomato sauce, mozzarella, and fresh basil',
          'price': 12.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?w=400',
          'category': 'Pizza',
          'isAvailable': true,
          'tags': ['Vegetarian', 'Classic'],
          'rating': 4.5,
        },
        {
          'restaurantId': restaurantIds[0],
          'name': 'Pepperoni Pizza',
          'description': 'Loaded with pepperoni and extra cheese',
          'price': 14.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1628840042765-356cda07504e?w=400',
          'category': 'Pizza',
          'isAvailable': true,
          'tags': ['Meat', 'Popular'],
          'rating': 4.7,
        },
        {
          'restaurantId': restaurantIds[0],
          'name': 'Garlic Bread',
          'description': 'Crispy bread with garlic butter and herbs',
          'price': 5.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1573140401552-3fab0b24f4e4?w=400',
          'category': 'Sides',
          'isAvailable': true,
          'tags': ['Vegetarian', 'Side'],
          'rating': 4.6,
        },

        // Burger King Items
        {
          'restaurantId': restaurantIds[1],
          'name': 'Classic Cheeseburger',
          'description':
              'Beef patty with cheese, lettuce, tomato, and special sauce',
          'price': 8.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400',
          'category': 'Burgers',
          'isAvailable': true,
          'tags': ['Beef', 'Classic'],
          'rating': 4.4,
        },
        {
          'restaurantId': restaurantIds[1],
          'name': 'Crispy Chicken Burger',
          'description': 'Fried chicken breast with mayo and pickles',
          'price': 9.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1606755962773-d324e0a13086?w=400',
          'category': 'Burgers',
          'isAvailable': true,
          'tags': ['Chicken', 'Crispy'],
          'rating': 4.5,
        },
        {
          'restaurantId': restaurantIds[1],
          'name': 'French Fries',
          'description': 'Golden crispy fries with salt',
          'price': 3.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1573080496219-bb080dd4f877?w=400',
          'category': 'Sides',
          'isAvailable': true,
          'tags': ['Vegetarian', 'Side'],
          'rating': 4.2,
        },

        // Sushi House Items
        {
          'restaurantId': restaurantIds[2],
          'name': 'California Roll',
          'description':
              'Crab, avocado, and cucumber wrapped in rice and seaweed',
          'price': 10.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1579584425555-c3ce17fd4351?w=400',
          'category': 'Sushi',
          'isAvailable': true,
          'tags': ['Seafood', 'Popular'],
          'rating': 4.6,
        },
        {
          'restaurantId': restaurantIds[2],
          'name': 'Salmon Nigiri',
          'description': 'Fresh salmon over pressed sushi rice',
          'price': 12.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1617196034796-73dfa7b1fd56?w=400',
          'category': 'Sushi',
          'isAvailable': true,
          'tags': ['Seafood', 'Salmon'],
          'rating': 4.8,
        },
        {
          'restaurantId': restaurantIds[2],
          'name': 'Miso Soup',
          'description': 'Traditional Japanese soup with tofu and seaweed',
          'price': 4.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1588566565463-180a5b2090d2?w=400',
          'category': 'Soups',
          'isAvailable': true,
          'tags': ['Vegetarian', 'Soup'],
          'rating': 4.4,
        },

        // Taco Fiesta Items
        {
          'restaurantId': restaurantIds[3],
          'name': 'Beef Tacos',
          'description':
              'Three soft tacos with seasoned beef, lettuce, and cheese',
          'price': 9.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?w=400',
          'category': 'Tacos',
          'isAvailable': true,
          'tags': ['Beef', 'Mexican'],
          'rating': 4.5,
        },
        {
          'restaurantId': restaurantIds[3],
          'name': 'Chicken Burrito',
          'description':
              'Large flour tortilla filled with chicken, rice, beans, and salsa',
          'price': 11.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1626700051175-6818013e1d4f?w=400',
          'category': 'Burritos',
          'isAvailable': true,
          'tags': ['Chicken', 'Filling'],
          'rating': 4.6,
        },
        {
          'restaurantId': restaurantIds[3],
          'name': 'Nachos Supreme',
          'description':
              'Tortilla chips with cheese, jalapeños, and sour cream',
          'price': 7.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1513456852971-30c0b8199d4d?w=400',
          'category': 'Appetizers',
          'isAvailable': true,
          'tags': ['Vegetarian', 'Spicy'],
          'rating': 4.3,
        },

        // Pasta Paradise Items
        {
          'restaurantId': restaurantIds[4],
          'name': 'Spaghetti Carbonara',
          'description': 'Classic pasta with eggs, cheese, and bacon',
          'price': 13.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1612874742237-6526221588e3?w=400',
          'category': 'Pasta',
          'isAvailable': true,
          'tags': ['Pasta', 'Bacon', 'Classic'],
          'rating': 4.7,
        },
        {
          'restaurantId': restaurantIds[4],
          'name': 'Fettuccine Alfredo',
          'description': 'Creamy alfredo sauce with fettuccine pasta',
          'price': 12.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1645112411341-6c4fd023714a?w=400',
          'category': 'Pasta',
          'isAvailable': true,
          'tags': ['Pasta', 'Creamy', 'Vegetarian'],
          'rating': 4.6,
        },
        {
          'restaurantId': restaurantIds[4],
          'name': 'Caesar Salad',
          'description': 'Romaine lettuce with parmesan and croutons',
          'price': 6.99,
          'imageUrl':
              'https://images.unsplash.com/photo-1546793665-c74683f339c1?w=400',
          'category': 'Salads',
          'isAvailable': true,
          'tags': ['Vegetarian', 'Healthy', 'Salad'],
          'rating': 4.4,
        },
      ];

      // Add menu items
      for (var item in menuItems) {
        await firestore.collection('menu_items').add(item);
        if (kDebugMode) {
          print('✅ Added menu item: ${item['name']}');
        }
      }

      if (kDebugMode) {
        print(
            '🎉 Firestore populated successfully with ${restaurants.length} restaurants and ${menuItems.length} menu items!',);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error populating Firestore: $e');
      }
      rethrow;
    }
  }
}
