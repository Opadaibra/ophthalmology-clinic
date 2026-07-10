import 'dart:async';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../data/models/patient_model.dart';
import '../data/repositories/patient_repository.dart';
import 'package:provider/provider.dart';

class PatientSearchBar extends StatefulWidget {
  final Function(PatientModel) onPatientSelected;
  final String hint;
  final bool autofocus;

  PatientSearchBar({
    super.key,
    required this.onPatientSelected,
    this.hint = 'ابحث باسم المريض أو رقم الهوية أو الهاتف...',
    this.autofocus = false,
  });

  @override
  State<PatientSearchBar> createState() => _PatientSearchBarState();
}

class _PatientSearchBarState extends State<PatientSearchBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  List<PatientModel> _results = [];
  bool _isLoading = false;
  Timer? _debounce;
  bool _showDropdown = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        Future.delayed(Duration(milliseconds: 200), () {
          if (mounted) _closeDropdown();
        });
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    _closeDropdown();
    super.dispose();
  }

  void _onChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() {
        _results = [];
        _showDropdown = false;
      });
      _closeDropdown();
      return;
    }
    _debounce = Timer(Duration(milliseconds: 300), () async {
      setState(() => _isLoading = true);
      final repo = context.read<PatientRepository>();
      final results = await repo.searchSync(query);
      if (mounted) {
        setState(() {
          _results = results;
          _isLoading = false;
          _showDropdown = results.isNotEmpty || query.trim().length >= 2;
        });
        if (_showDropdown) {
          _showOverlay();
        } else {
          _closeDropdown();
        }
      }
    });
  }

  void _showOverlay() {
    _closeDropdown();
    _overlayEntry = _buildOverlay();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _buildOverlay() {
    return OverlayEntry(
      builder: (context) => Positioned(
        width: 500,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, 52),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(10),
            color: Colors.white,
            child: StatefulBuilder(
              builder: (ctx, setS) {
                return ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 300),
                  child: _isLoading
                      ? Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      : _results.isEmpty
                          ? Padding(
                              padding: EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Icon(Icons.search_off, color: AppColors.textLight, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    'لا توجد نتائج لـ "${_controller.text}"',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 13,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.all(6),
                              itemCount: _results.length,
                              separatorBuilder: (_, __) => Divider(height: 1),
                              itemBuilder: (_, i) {
                                final p = _results[i];
                                return ListTile(
                                  dense: true,
                                  leading: CircleAvatar(
                                    radius: 18,
                                    backgroundColor: AppColors.primaryVeryLight,
                                    child: Text(
                                      p.fullName.isNotEmpty ? p.fullName[0] : '؟',
                                      style: TextStyle(
                                        fontFamily: 'Cairo',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    p.fullName,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${p.phone} • ${p.ageDisplay}${p.bloodGroup != null ? ' • ${p.bloodGroup}' : ''}',
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  trailing: Icon(Icons.arrow_forward_ios,
                                      size: 12, color: AppColors.textLight),
                                  onTap: () {
                                    _controller.text = p.fullName;
                                    _closeDropdown();
                                    setState(() {
                                      _showDropdown = false;
                                      _results = [];
                                    });
                                    widget.onPatientSelected(p);
                                  },
                                );
                              },
                            ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        onChanged: _onChanged,
        style: TextStyle(fontFamily: 'Cairo', fontSize: 14),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textLight),
          prefixIcon: _isLoading
              ? Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  ),
                )
              : Icon(Icons.search, color: AppColors.primary, size: 22),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, size: 18, color: AppColors.textLight),
                  onPressed: () {
                    _controller.clear();
                    _closeDropdown();
                    setState(() {
                      _results = [];
                      _showDropdown = false;
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      ),
    );
  }
}