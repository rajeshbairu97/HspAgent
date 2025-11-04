import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/patient_models.dart';
import '../../../providers/booking_provider.dart';
import '../../../providers/patient_provider.dart';
import '../../../models/booking_data.dart';
import 'package:shared_preferences/shared_preferences.dart';


class PatientDetailsScreen extends StatefulWidget {
  const PatientDetailsScreen({Key? key}) : super(key: key);

  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends State<PatientDetailsScreen> {
  late PatientDetailsProvider provider;

  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _ageController = TextEditingController();
  final _streetController = TextEditingController();
  final _houseController = TextEditingController();
  final _regNoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      provider = context.read<PatientDetailsProvider>();
      await provider.loadLastEnteredDetails();

      if(BookingData.patientName.isNotEmpty)
        {
          print("Auto FIll called");
          _autoFillControllers();
        }
      // _populateControllers();

      final prefs = await SharedPreferences.getInstance();
      final userMobileNo = prefs.getString('mobileNumber') ?? "";

      print("Patient List of $userMobileNo");


      // Fetch patient list only once
      await provider.fetchPatients(userMobileNo); // pass default mobile if needed
    });
  }

  void _autoFillControllers() {
    provider.name=BookingData.patientName;
    provider.mobileNo=BookingData.mobileNumber;
    provider.age=BookingData.age;
    provider.street=BookingData.place;
    provider.houseName=BookingData.houseName;
    provider.regNo=BookingData.registrationNo;


    _nameController.text =BookingData.patientName;
    _mobileController.text = BookingData.mobileNumber;
    _ageController.text = BookingData.age;
    _streetController.text = BookingData.place;
    _houseController.text = BookingData.houseName;
    _regNoController.text = BookingData.registrationNo;
    setState(() {});
  }

  void _populateControllers() {
    _nameController.text = provider.name;
    _mobileController.text = provider.mobileNo;
    _ageController.text = provider.age;
    _streetController.text = provider.street;
    _houseController.text = provider.houseName;
    _regNoController.text = provider.regNo;
    setState(() {});
  }

  void _searchByRegNo() {
    if (_regNoController.text.isEmpty) return;
    bool found = provider.searchPatientByRegNo(_regNoController.text);

    if (found) {
      _populateControllers();
    }

    // if (!found) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text("Patient not found")),
    //   );
    // } else {
    //   _populateControllers();
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PatientDetailsProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Token display
                Text(
                  "Token No: ${BookingData.selectedToken?.tokenNo}",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Patient Type toggle
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      width: 150,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<int>(
                            value: 0,
                            groupValue: provider.patientType,
                            onChanged: (value) {
                              if (value != null) provider.setPatientType(value);
                            },
                            materialTapTargetSize: MaterialTapTargetSize
                                .shrinkWrap, // makes circle smaller
                          ),
                          const SizedBox(width: 4),
                          // small space between circle and text
                          const Text("Ex Patient"),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 150,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<int>(
                            value: 1,
                            groupValue: provider.patientType,
                            onChanged: (value) {
                              if (value != null) provider.setPatientType(value);
                              BookingData.isValidRegNo=false;
                              provider.regNo="0";
                            },
                            materialTapTargetSize: MaterialTapTargetSize
                                .shrinkWrap, // makes circle smaller
                          ),
                          const SizedBox(width: 4),
                          // small space between circle and text
                          const Text("New Patient"),
                        ],
                      ),
                    ),
                  ],
                ),

                // Wrap(
                //   children: [
                //     Expanded(
                //       child: RadioListTile<int>(
                //         title: const Text("Ex Patient"),
                //         value: 0,
                //         groupValue: provider.patientType,
                //         onChanged: (value) {
                //           if (value != null) provider.setPatientType(value);
                //         },
                //       ),
                //     ),
                //     Expanded(
                //       child: RadioListTile<int>(
                //         title: const Text("New Patient"),
                //         value: 1,
                //         groupValue: provider.patientType,
                //         onChanged: (value) {
                //           if (value != null) provider.setPatientType(value);
                //         },
                //       ),
                //     ),
                //   ],
                // ),
                const SizedBox(height: 16),

                // RegNo field (only for Ex Patient)
                if (provider.patientType == 0)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _regNoController,
                          decoration: const InputDecoration(
                            labelText: "Registration No",
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: (val) {
                            // 1️⃣ Ensure text always starts with 'H'
                            if (!val.startsWith("H")) {
                              final newText =
                                  "H${val.replaceAll(RegExp(r'[^0-9-]'), '')}";
                              _regNoController.text = newText;
                              _regNoController.selection =
                                  TextSelection.fromPosition(
                                    TextPosition(
                                      offset: _regNoController.text.length,
                                    ),
                                  );
                              return;
                            }

                            // 2️⃣ Automatically insert '-' after 2 characters (e.g., H15 → H1-5)
                            if (val.length == 3 && !val.contains("-")) {
                              final newText =
                                  "${val.substring(0, 3)}-${val.substring(3)}";
                              _regNoController.text = newText;
                              _regNoController.selection =
                                  TextSelection.fromPosition(
                                    TextPosition(
                                      offset: _regNoController.text.length,
                                    ),
                                  );
                              return;
                            }

                            // 3️⃣ Call provider search (dynamic filtering)
                            // provider.searchPatientByRegNo(val);

                            _searchByRegNo();

                            // 4️⃣ Update provider’s regNo field (optional if needed elsewhere)
                            provider.setField('regNo', val);
                          },
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 16),

                // Other patient details
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                  onChanged: (val) => provider.setField('name', val),
                ),
                TextField(
                  controller: _mobileController,
                  decoration: const InputDecoration(labelText: "Mobile Number"),
                  keyboardType: TextInputType.phone,
                  onChanged: (val) => provider.setField('mobile', val),
                ),
                TextField(
                  controller: _ageController,
                  decoration: const InputDecoration(labelText: "Age"),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => provider.setField('age', val),
                ),
                TextField(
                  controller: _streetController,
                  decoration: const InputDecoration(labelText: "Street"),
                  onChanged: (val) => provider.setField('street', val),
                ),
                TextField(
                  controller: _houseController,
                  decoration: const InputDecoration(labelText: "House Name"),
                  onChanged: (val) => provider.setField('house', val),
                ),

                const SizedBox(height: 16),

                // Gender selection
                // Gender selection
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      width: 100,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<int>(
                            value: 1,
                            groupValue: provider.selectedGender,
                            onChanged: (value) {
                              if (value != null) provider.setGender(value);
                            },
                            materialTapTargetSize: MaterialTapTargetSize
                                .shrinkWrap, // makes circle smaller
                          ),
                          const SizedBox(width: 4),
                          // small space between circle and text
                          const Text("Male"),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<int>(
                            value: 2,
                            groupValue: provider.selectedGender,
                            onChanged: (value) {
                              if (value != null) provider.setGender(value);
                            },
                            materialTapTargetSize: MaterialTapTargetSize
                                .shrinkWrap, // makes circle smaller
                          ),
                          const SizedBox(width: 4),
                          // small space between circle and text
                          const Text("Female"),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<int>(
                            value: 3,
                            groupValue: provider.selectedGender,
                            onChanged: (value) {
                              if (value != null) provider.setGender(value);
                            },
                            materialTapTargetSize: MaterialTapTargetSize
                                .shrinkWrap, // makes circle smaller
                          ),
                          const SizedBox(width: 4),
                          // small space between circle and text
                          const Text("Other"),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      final error = provider.validateFields();
                      if (error != null) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(error)));
                        return;
                      }

                      // Get all entered patient details
                      final bookToken = provider.getBookToken();

                      // ✅ Save patient details into BookingData (similar to Kotlin)
                      BookingData.patientName = bookToken.patientName;
                      BookingData.mobileNumber = bookToken.mobileNumber;
                      BookingData.age = bookToken.age;
                      BookingData.gender = bookToken.gender;
                      BookingData.place = bookToken.place;
                      BookingData.houseName = bookToken.houseName;
                      BookingData.registrationNo = bookToken.registrationNo;
                      BookingData.patientId = bookToken.patientId;

                      // Optional: flag to indicate valid RegNo (like in Kotlin)
                      BookingData.isValidRegNo =
                          provider.searchPatientByRegNo(bookToken.registrationNo);

                      // Optional: save the patient list if needed later
                      BookingData.patientDetailsList = provider.allPatients;

                      print("✅ BookingData Updated:");
                      print("Name: ${BookingData.patientName}");
                      print("Mobile: ${BookingData.mobileNumber}");
                      print("RegNo: ${BookingData.registrationNo}");
                      print("Age: ${BookingData.age}");
                      print("Gender: ${BookingData.gender}");
                      print("House: ${BookingData.houseName}");
                      print("Place: ${BookingData.place}");

                      Provider.of<BookingProvider>(context, listen: false).nextStep();

                    },
                    child: const Text("Continue"),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _ageController.dispose();
    _streetController.dispose();
    _houseController.dispose();
    _regNoController.dispose();
    super.dispose();
  }
}
