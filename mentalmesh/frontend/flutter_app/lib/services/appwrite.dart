import 'package:appwrite/appwrite.dart';

Client client = Client()
    .setEndpoint('https://nyc.cloud.appwrite.io/v1')
    .setProject('69afa4b1002be807660c');

Account account = Account(client);
Databases databases = Databases(client);
Storage storage = Storage(client);
