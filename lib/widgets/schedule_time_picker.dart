import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Future<TimeOfDay?> showScheduleTimePicker(
  BuildContext context, {
  required String initialValue,
}) =>
    showDialog<TimeOfDay>(
      context: context,
      builder: (_) => _ScheduleTimeDialog(initialValue: initialValue),
    );

class _ScheduleTimeDialog extends StatefulWidget {
  const _ScheduleTimeDialog({required this.initialValue});
  final String initialValue;

  @override
  State<_ScheduleTimeDialog> createState() => _ScheduleTimeDialogState();
}

class _ScheduleTimeDialogState extends State<_ScheduleTimeDialog> {
  late int _hour;
  late int _minute;
  late final FixedExtentScrollController _hours;
  late FixedExtentScrollController _minutes;
  final _retired = <FixedExtentScrollController>[];

  @override
  void initState() {
    super.initState();
    final parts = widget.initialValue.split(':');
    _hour = (int.tryParse(parts.first) ?? 8).clamp(6, 22).toInt();
    _minute = parts.length == 2
        ? (int.tryParse(parts[1]) ?? 0).clamp(0, 59).toInt()
        : 0;
    if (_hour == 22) _minute = 0;
    _hours = FixedExtentScrollController(initialItem: _hour - 6);
    _minutes = FixedExtentScrollController(initialItem: _minute);
  }

  void _changeHour(int index) {
    final next = index + 6;
    final changesMinuteRange = (_hour == 22) != (next == 22);
    setState(() {
      _hour = next;
      if (_hour == 22) _minute = 0;
      if (changesMinuteRange) {
        _retired.add(_minutes);
        _minutes = FixedExtentScrollController(initialItem: _minute);
      }
    });
  }

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    for (final controller in _retired) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget _wheel({
    required FixedExtentScrollController controller,
    required int count,
    required ValueChanged<int> onChanged,
    int offset = 0,
    Key? pickerKey,
  }) =>
      SizedBox(
        width: 84,
        child: CupertinoPicker(
          key: pickerKey,
          scrollController: controller,
          itemExtent: 44,
          diameterRatio: 1.8,
          squeeze: 1,
          selectionOverlay: null,
          onSelectedItemChanged: onChanged,
          children: List.generate(
            count,
            (index) => Center(
              child: Text(
                (index + offset).toString().padLeft(2, '0'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: const Color(0xFF1D1D20),
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Seleccionar hora',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Horario permitido: 06:00 a 22:00',
                  style: TextStyle(color: Colors.white70),
                ),
                SizedBox(
                  height: 205,
                  child: Center(
                    child: SizedBox(
                      width: 208,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: const Color(0xFF39393F),
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          CupertinoTheme(
                            data: const CupertinoThemeData(
                              brightness: Brightness.dark,
                              primaryColor: Colors.white,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _wheel(
                                  controller: _hours,
                                  count: 17,
                                  offset: 6,
                                  onChanged: _changeHour,
                                ),
                                const SizedBox(
                                  width: 26,
                                  child: Center(
                                    child: Text(
                                      ':',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                _wheel(
                                  pickerKey: ValueKey(_hour == 22),
                                  controller: _minutes,
                                  count: _hour == 22 ? 1 : 60,
                                  onChanged: (value) => setState(
                                    () => _minute = _hour == 22 ? 0 : value,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(
                        context,
                        TimeOfDay(
                            hour: _hour, minute: _hour == 22 ? 0 : _minute),
                      ),
                      child: const Text(
                        'Aceptar',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}
