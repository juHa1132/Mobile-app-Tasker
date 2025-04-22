import 'package:appwrite/appwrite.dart';

class AppwriteService {
  static Client getClient() {
    Client client = Client();
    client 
    .setEndpoint("https://fra.cloud.appwrite.io/v1")
    .setProject('6802401f002ae3122ae0')
    .setSelfSigned(status: true);
    return client;
  }

  static Databases getDatabases() {
    return Databases(getClient());
  }

  static Account getAccount() {
    return Account(getClient());
  }

  static Storage getStorage() {
    return Storage(getClient());
  }
}