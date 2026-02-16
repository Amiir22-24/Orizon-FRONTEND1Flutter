// lib/core/providers/contract_provider.dart
import 'package:flutter/material.dart';
import '../models/contract.dart';
import '../services/contract_service.dart';

class ContractProvider with ChangeNotifier {
  final ContractService _contractService = ContractService();

  List<Contract> _contracts = [];
  Contract? _selectedContract;
  bool _isLoading = false;
  String? _errorMessage;

  List<Contract> get contracts => _contracts;
  Contract? get selectedContract => _selectedContract;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchContracts({String? status, int page = 1}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _contracts = await _contractService.getContracts(status: status, page: page);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchContractById(int contractId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedContract = await _contractService.getContractById(contractId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createContract(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final contract = await _contractService.createContract(data);
      _contracts.add(contract);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
