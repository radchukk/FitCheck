import 'package:flutter/material.dart';
import 'package:fitcheck/app_theme.dart';
import 'package:fitcheck/models/user_model.dart';
import 'package:fitcheck/models/client_model.dart';
import 'package:fitcheck/services/database_helper.dart';
import 'package:fitcheck/screens/home/add_client_screen.dart';
import 'package:fitcheck/screens/home/client_details_screen.dart';
import 'dart:io';

const _kAppBarTitleStyle = TextStyle(
  fontWeight: FontWeight.w900,
  fontSize: 28,
  color: Colors.white,
  letterSpacing: 1.5,
  shadows: [
    Shadow(offset: Offset(0, 2), blurRadius: 4.0, color: Colors.black12),
  ],
);

class HomeScreen extends StatefulWidget {
  final User trainer;

  const HomeScreen({super.key, required this.trainer});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Client>> _clientsFuture;

  @override
  void initState() {
    super.initState();
    _refreshClients();
  }

  void _refreshClients() {
    setState(() {
      _clientsFuture = DatabaseHelper.instance.getClients(widget.trainer.id!);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGreen,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 100,

        title: Padding(
          padding: const EdgeInsets.only(top: 20.0, left: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'МОЇ КЛІЄНТИ',
                style: _kAppBarTitleStyle,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.fitness_center, size: 14, color: Colors.white.withOpacity(0.8)),
                  const SizedBox(width: 6),
                  Text(
                    'Тренер: ${widget.trainer.firstName}',
                    style: TextStyle(
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(8.0),
          child: Container(
            margin: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 8.0),
            height: 3.0,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(2.0),
            ),
          ),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddClientScreen(trainerId: widget.trainer.id!),
            ),
          );

          if (result == true) {
            _refreshClients();
          }
        },
        backgroundColor: AppColors.secondaryPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: Column(
        children: [
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: FutureBuilder<List<Client>>(
                  future: _clientsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Помилка: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
                    }

                    final clients = snapshot.data!;

                    if (clients.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline, size: 80, color: Colors.white.withOpacity(0.4)),
                            const SizedBox(height: 16),
                            Text('У вас поки немає клієнтів', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 18, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 8),
                            Text('Натисніть + щоб додати першого', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.only(top: 20, left: 16, right: 16, bottom: 80),
                      itemCount: clients.length,
                      itemBuilder: (context, index) {
                        final client = clients[index];
                        return Card(
                          color: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          shadowColor: Colors.black.withOpacity(0.1),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: CircleAvatar(
                              radius: 26,
                              backgroundColor: AppColors.secondaryPurple.withOpacity(0.1),
                              backgroundImage: client.photoPath != null ? FileImage(File(client.photoPath!)) : null,
                              child: client.photoPath == null
                                  ? Text(client.firstName.isNotEmpty ? client.firstName[0].toUpperCase() : '?', style: const TextStyle(color: AppColors.secondaryPurple, fontWeight: FontWeight.bold, fontSize: 20))
                                  : null,
                            ),
                            title: Text('${client.firstName} ${client.lastName}', style: TextStyle(color: AppColors.primaryGreen.shade900, fontWeight: FontWeight.bold, fontSize: 18)),
                            subtitle: client.notes.isNotEmpty
                                ? Padding(padding: const EdgeInsets.only(top: 4.0), child: Text(client.notes, style: TextStyle(color: Colors.grey.shade600, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis))
                                : null,
                            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
                            onTap: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => ClientDetailsScreen(client: client))
                              ).then((_) => _refreshClients());
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}