import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../../../models/booking_data.dart';
import '../../../models/token_details.dart';
import '../../../providers/booking_provider.dart';
import '../../../viewmodels/doctor_viewmodel.dart';
import '../../../widgets/token_card.dart';
import 'package:provider/provider.dart';

class SelectTokenScreen extends StatefulWidget {
  const SelectTokenScreen({Key? key}) : super(key: key);

  @override
  State<SelectTokenScreen> createState() => _SelectTokenScreenState();
}

class _SelectTokenScreenState extends State<SelectTokenScreen> {
  final DoctorViewModel doctorViewModel = DoctorViewModel();

  bool _isLoading = true;
  bool _isEmpty = false;
  bool _isBookedView = false;

  List<TokenDetails> _availableTokens = [];
  List<TokenDetails> _bookedTokens = [];

  @override
  void initState() {
    super.initState();
    _fetchAvailableTokens();
  }

  void _fetchAvailableTokens() async {
    setState(() {
      _isLoading = true;
      _isEmpty = false;
      _isBookedView = false;
    });

    final tokens = await doctorViewModel.getTokenDetails(
      BookingData.selectedShift!.shiftId,
      BookingData.selectedDoctor!.doctorId,
      BookingData.selectedTokenFormat,
    );

    setState(() {
      _availableTokens = tokens;
      _isEmpty = tokens.isEmpty;
      _isLoading = false;
    });
  }

  void _fetchBookedTokens() async {
    setState(() {
      _isLoading = true;
      _isEmpty = false;
      _isBookedView = true;
    });

    final tokens = await doctorViewModel.getBookedTokenDetails(
      BookingData.selectedShift!.shiftId,
      BookingData.selectedDoctor!.doctorId,
      BookingData.selectedTokenFormat,
    );

    setState(() {
      _bookedTokens = tokens;
      _isEmpty = tokens.isEmpty;
      _isLoading = false;
    });
  }

  void _onTokenSelected(TokenDetails token) {
    BookingData.selectedToken = token;
    print("Sel Token Time - ${BookingData.selectedToken!.opTime.date.substring(11, 19)}");
    // Navigator.pushNamed(context, '/nextStep');
    Provider.of<BookingProvider>(context, listen: false).nextStep();

  }

  @override
  Widget build(BuildContext context) {
    final tokens = _isBookedView ? _bookedTokens : _availableTokens;

    return Scaffold(
      body: Column(
        children: [
          _buildAppBar(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _isEmpty
                ? _buildEmptyContent()
                : Padding(
              padding: const EdgeInsets.all(6),
              child: MasonryGridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                itemCount: tokens.length,
                itemBuilder: (context, index) {
                  return TokenCard(
                    token: tokens[index],
                    onSelect: () => _onTokenSelected(tokens[index]),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xff6a11cb), Color(0xff2575fc)],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              _isBookedView ? Icons.arrow_back : Icons.calendar_today,
              color: Colors.white,
            ),
            onPressed: () {
              if (_isBookedView) {
                _fetchAvailableTokens();
              }
            },
          ),
          Text(
            _isBookedView ? "Booked Tokens" : "Available Tokens",
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          GestureDetector(
            onTap: _fetchBookedTokens,
            child: Visibility(
              visible: !_isBookedView,
              child: const Text(
                "Goto Booked Tokens",
                style: TextStyle(
                    color: Colors.blue, decoration: TextDecoration.underline),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.medical_services, size: 160, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            "Sorry! No Tokens Available",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
