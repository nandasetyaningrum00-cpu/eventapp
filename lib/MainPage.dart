import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class mainPage extends StatefulWidget {
  final String username;

  const mainPage({
    super.key,
    required this.username,
  });

  @override
  State<mainPage> createState() => _mainPageState();
}

class _mainPageState extends State<mainPage> {
final formatRupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
  final url =
      Uri.parse('http://10.253.81.57/App_Keuangan_API/catatan.php');

  Future<List<dynamic>> getcatatan_keuangan() async {

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Gagal memuat data');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }

  Future<void> postCatatanKeuangan(
      String nominal, String kategori) async {
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nominal": nominal,
          "kategori": kategori,
        }),
      );

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);

        if (responseData['status'] == 'sukses') {
          setState(() {});

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data berhasil ditambahkan'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> updateCatatan(
      String id,
      String nominal,
      String kategori) async {
    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id": id,
          "nominal": nominal,
          "kategori": kategori,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {});

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data berhasil diupdate'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> deleteCatatan(String id) async {
    try {
      final response = await http.delete(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id": id,
        }),
      );

      if (response.statusCode == 200) {
        setState(() {});

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data berhasil dihapus'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void tampilkanForm(BuildContext context) {
    final TextEditingController nominalController =
        TextEditingController();

    final List<String> kategoriList = [
      'pemasukan',
      'belanja'
    ];

    String kategoriDipilih = 'pemasukan';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Tambah Catatan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: nominalController,
                    keyboardType:
                        TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  DropdownButtonFormField(
                    value: kategoriDipilih,
                    items: kategoriList.map((e) {
                      return DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() {
                        kategoriDipilih = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () async {
                      await postCatatanKeuangan(
                        nominalController.text,
                        kategoriDipilih,
                      );

                      Navigator.pop(context);
                    },
                    child: const Text('Simpan'),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void tampilkanFormEdit(
    BuildContext context,
    Map<String, dynamic> catatan,
  ) {
    final TextEditingController nominalController =
        TextEditingController(
      text: catatan['nominal'].toString(),
    );

    final List<String> kategoriList = [
      'pemasukan',
      'belanja'
    ];

    String kategoriDipilih =
    catatan['kategori'].toString().toLowerCase();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom:
                    MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  const Text(
                    'Edit Catatan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: nominalController,
                    keyboardType:
                        TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nominal',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  DropdownButtonFormField(
                    value: kategoriDipilih,
                    items: kategoriList.map((e) {
                      return DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setModalState(() {
                        kategoriDipilih = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: () async {
                      await updateCatatan(
                        catatan['id'].toString(),
                        nominalController.text,
                        kategoriDipilih,
                      );

                      Navigator.pop(context);
                    },
                    child: const Text('Update'),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
appBar: PreferredSize(
  preferredSize: const Size.fromHeight(90),
  child: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Color.fromARGB(255, 239, 156, 214),
          Color.fromARGB(255, 230, 186, 215),
        ],
      ),
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(30),
        bottomRight: Radius.circular(30),
      ),
    ),
child: SafeArea(
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: Row(
      children: [
        Container(
          width: 55,
          height: 55,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.account_balance_wallet,
            color: Colors.white,
            size: 30,
          ),
        ),

        const SizedBox(width: 15),

        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome Back, ${widget.username} 👋",
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                "MoneyTrack",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        const CircleAvatar(
          radius: 22,
          backgroundColor: Colors.white,
          child: Icon(
            Icons.person,
            color: Color.fromARGB(255, 209, 111, 163),
          ),
        ),
      ],
    ),
  ),
),
 ),
),

      body: FutureBuilder<List<dynamic>>(
        future: getcatatan_keuangan(),
        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Terjadi Kesalahan : ${snapshot.error}',
              ),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada catatan transaksi',
              ),
            );
          }

          List<dynamic> listData = snapshot.data!;

// Hitung total
double totalPemasukan = 0;
double totalBelanja = 0;

for (var item in listData) {
  double nominal =
      double.tryParse(item['nominal'].toString()) ?? 0;

  if (item['kategori']
          .toString()
          .toLowerCase() ==
      'pemasukan') {
    totalPemasukan += nominal;
  } else {
    totalBelanja += nominal;
  }
}

double saldo = totalPemasukan - totalBelanja;

return Column(
  children: [

    // CARD SALDO
    Container(
      margin: const EdgeInsets.all(15),
      padding: const EdgeInsets.all(20),
     decoration: BoxDecoration(
  gradient: const LinearGradient(
    colors: [
          Color.fromARGB(255, 239, 156, 214),
          Color.fromARGB(255, 230, 186, 215),
    ],
  ),
  borderRadius: BorderRadius.circular(20),
  boxShadow: [
    BoxShadow(
      color: Colors.deepPurple.withOpacity(0.25),
      blurRadius: 15,
      offset: const Offset(0, 8),
    ),
  ],
),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          const Text(
            "Saldo Saat Ini",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),

          const SizedBox(height: 8),

          Text(
  formatRupiah.format(saldo),
  style: const TextStyle(
    color: Colors.white,
    fontSize: 28,
    fontWeight: FontWeight.bold,
  ),
),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  const Text(
                    "Pemasukan",
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                  Text(
                    formatRupiah.format(totalPemasukan),
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  const Text(
                    "Belanja",
                    style: TextStyle(
                      color: Colors.white70,
                    ),
                  ),

                 Text(
                    formatRupiah.format(totalBelanja),
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),

   const Padding(
  padding: EdgeInsets.symmetric(horizontal: 20),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        "Riwayat Transaksi",
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
      Icon(
        Icons.history,
        color: Color.fromARGB(255, 218, 55, 161),
      ),
    ],
  ),
),

const SizedBox(height: 15),

Expanded(
  child: ListView.builder(
    itemCount: listData.length,
    itemBuilder: (context, index) {

      var catatan = listData[index];

      bool isPemasukan =
          catatan['kategori']
                  .toString()
                  .toLowerCase() ==
              'pemasukan';

      return Container(
        margin: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 10,
          ),

          leading: Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: isPemasukan
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              borderRadius:
                  BorderRadius.circular(15),
            ),
            child: Icon(
              isPemasukan
                  ? Icons.arrow_downward
                  : Icons.shopping_cart,
              color: isPemasukan
                  ? Colors.green
                  : Colors.red,
            ),
          ),

          title: Text(
            formatRupiah.format(
              double.parse(
                catatan['nominal']
                    .toString(),
              ),
            ),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          subtitle: Text(
            catatan['kategori'],
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),

          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [

              IconButton(
                icon: const Icon(
                  Icons.edit_rounded,
                  color: Colors.blue,
                ),
                onPressed: () {
                  tampilkanFormEdit(
                    context,
                    catatan,
                  );
                },
              ),

              IconButton(
                icon: const Icon(
                  Icons.delete_rounded,
                  color: Colors.red,
                ),
                onPressed: () async {

                  bool? hapus =
                      await showDialog<bool>(
                    context: context,
                    builder: (_) =>
                        AlertDialog(
                      title: const Text(
                        'Konfirmasi',
                      ),
                      content: const Text(
                        'Hapus data ini?',
                      ),
                      actions: [

                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              context,
                              false,
                            );
                          },
                          child: const Text(
                            'Batal',
                          ),
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              context,
                              true,
                            );
                          },
                          child: const Text(
                            'Hapus',
                          ),
                        ),
                      ],
                    ),
                  );

                  if (hapus == true) {
                    await deleteCatatan(
                      catatan['id']
                          .toString(),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      );
    },
  ),
),
],
);
},
),
floatingActionButton: FloatingActionButton(
  backgroundColor: const Color.fromARGB(255, 242, 175, 213),
  elevation: 8,
  child: const Icon(
    Icons.add,
    color: Colors.white,
  ),
  onPressed: () {
    tampilkanForm(context);
  },
),
);
  }
}