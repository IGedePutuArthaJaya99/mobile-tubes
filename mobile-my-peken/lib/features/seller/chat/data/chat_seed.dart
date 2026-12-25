import '../models/chat_models.dart';

const kSeedChatThreads = [
  ChatThread(
    id: 'chat-1',
    name: 'Sakamoto-san',
    avatar: 'assets/images/Sakamoto.jpg',
    messages: [
      ChatMessage(
        id: 'm1',
        text: 'Halo kak, apakah Kopi Arabika Kintamani ready stok hari ini?',
        isSeller: false,
        time: '09:15',
      ),
      ChatMessage(
        id: 'm2',
        text: 'Halo kak! Ready ya, bisa langsung kirim instan area Denpasar & Badung.',
        isSeller: true,
        time: '09:17',
      ),
    ],
  ),
  ChatThread(
    id: 'chat-2',
    name: 'Ni Luh Sari',
    avatar: 'assets/images/Sakamoto.jpg',
    messages: [
      ChatMessage(
        id: 'm3',
        text: 'Kak, paket grosir 5x bisa campur varian tidak?',
        isSeller: false,
        time: '10:42',
      ),
    ],
  ),
];
