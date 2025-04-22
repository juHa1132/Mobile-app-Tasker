
import 'dart:convert';

import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

part 'auth_service.g.dart';

class AuthService {
  final Client client;
  final Account account;

  AuthService()
      : client = Client()
          .setEndpoint("https://fra.cloud.appwrite.io/v1")
          .setProject("6802401f002ae3122ae0"),
        account = Account(Client()
          .setEndpoint("https://fra.cloud.appwrite.io/v1")
          .setProject("6802401f002ae3122ae0"));

  Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('currentUser');

      if (userJson != null) {
        return User.fromJson(json.decode(userJson));
      }

      // If there's no user in SharedPreferences, fetch from Appwrite
      try {
        final appwriteUser = await account.get();

        final user = User(
          id: appwriteUser.$id,
          email: appwriteUser.email,
          name: appwriteUser.name,
          connectedCalendarsIds: [],
          isActive: true,
        );

        // Save user to SharedPreferences
        prefs.setString('current_user', json.encode(user.toJson()));

        return user;
      } catch (e) {
        // User not logged in
        return null;
      }
    } catch(e) {
      print("Error in getCurrentUser: $e");
      return null;
    }
  }

  // Method to login user
  Future<User?> login(String email, String password) async {
    try {
      await account.createEmailPasswordSession(email: email, password: password);
      final appwriteUser = await account.get();

      final user = User(
        id: appwriteUser.$id,
        email: appwriteUser.email,
        name: appwriteUser.name,
        connectedCalendarsIds: [],
        isActive: true,
      );

      // Save user to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('current_user', json.encode(user.toJson()));

      return user;
    } catch (e) {
      print("Error in login: $e");
      return null;
    }
  }

  // Method to register user
  Future<User?> register(String name, String email, String password) async {
    try {
      await account.create(
        userId: ID.unique(),
        email: email,
        password: password,
        name: name,
      );

      return await login(email, password);
    } catch (e) {
      print("Error in register: $e");
      return null;
    }
  }

  // Method to logout user
  Future<bool> logout() async {
    try {
      await account.deleteSession(sessionId: 'current');

      // Remove user from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      prefs.remove('current_user');
      return true;

    } catch (e) {
      print("Error in logout: $e");
      return false;
    }
  }
}

@riverpod
AuthService authService(Ref ref) {
  return AuthService();
}

@riverpod
Future<User?> currentUser(Ref ref) async {
  final authService = ref.watch(authServiceProvider);
  return authService.getCurrentUser();
}