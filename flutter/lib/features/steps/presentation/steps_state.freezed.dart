// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'steps_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StepsState {

 bool get loading; String? get selectedDate; int get selectedSteps; List<DailySteps> get history; bool get autoStepsEnabled;
/// Create a copy of StepsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StepsStateCopyWith<StepsState> get copyWith => _$StepsStateCopyWithImpl<StepsState>(this as StepsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StepsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StepsState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.selectedDate, _this.selectedDate) || other.selectedDate == _this.selectedDate)&&(identical(other.selectedSteps, _this.selectedSteps) || other.selectedSteps == _this.selectedSteps)&&const DeepCollectionEquality().equals(other.history, _this.history)&&(identical(other.autoStepsEnabled, _this.autoStepsEnabled) || other.autoStepsEnabled == _this.autoStepsEnabled));
}


@override
int get hashCode {
  final _this = this as StepsState;
  return Object.hash(runtimeType,_this.loading,_this.selectedDate,_this.selectedSteps,const DeepCollectionEquality().hash(_this.history),_this.autoStepsEnabled);
}

@override
String toString() {
  final _this = this as StepsState;
  return 'StepsState(loading: ${_this.loading}, selectedDate: ${_this.selectedDate}, selectedSteps: ${_this.selectedSteps}, history: ${_this.history}, autoStepsEnabled: ${_this.autoStepsEnabled})';
}


}

/// @nodoc
abstract mixin class $StepsStateCopyWith<$Res>  {
  factory $StepsStateCopyWith(StepsState value, $Res Function(StepsState) _then) = _$StepsStateCopyWithImpl;
@useResult
$Res call({
 bool loading, String? selectedDate, int selectedSteps, List<DailySteps> history, bool autoStepsEnabled
});




}
/// @nodoc
class _$StepsStateCopyWithImpl<$Res>
    implements $StepsStateCopyWith<$Res> {
  _$StepsStateCopyWithImpl(this._self, this._then);

  final StepsState _self;
  final $Res Function(StepsState) _then;

/// Create a copy of StepsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? selectedDate = freezed,Object? selectedSteps = null,Object? history = null,Object? autoStepsEnabled = null,}) {
  return _then(StepsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,selectedDate: freezed == selectedDate ? _self.selectedDate : selectedDate // ignore: cast_nullable_to_non_nullable
as String?,selectedSteps: null == selectedSteps ? _self.selectedSteps : selectedSteps // ignore: cast_nullable_to_non_nullable
as int,history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<DailySteps>,autoStepsEnabled: null == autoStepsEnabled ? _self.autoStepsEnabled : autoStepsEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StepsState].
extension StepsStatePatterns on StepsState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StepsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StepsState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StepsState value)  $default,){
final _that = this;
switch (_that) {
case _StepsState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StepsState value)?  $default,){
final _that = this;
switch (_that) {
case _StepsState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  String? selectedDate,  int selectedSteps,  List<DailySteps> history,  bool autoStepsEnabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StepsState() when $default != null:
return $default(_that.loading,_that.selectedDate,_that.selectedSteps,_that.history,_that.autoStepsEnabled);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  String? selectedDate,  int selectedSteps,  List<DailySteps> history,  bool autoStepsEnabled)  $default,) {final _that = this;
switch (_that) {
case _StepsState():
return $default(_that.loading,_that.selectedDate,_that.selectedSteps,_that.history,_that.autoStepsEnabled);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  String? selectedDate,  int selectedSteps,  List<DailySteps> history,  bool autoStepsEnabled)?  $default,) {final _that = this;
switch (_that) {
case _StepsState() when $default != null:
return $default(_that.loading,_that.selectedDate,_that.selectedSteps,_that.history,_that.autoStepsEnabled);case _:
  return null;

}
}

}

/// @nodoc


class _StepsState implements StepsState {
  const _StepsState({this.loading = true, this.selectedDate, this.selectedSteps = 0,  List<DailySteps> history = const <DailySteps>[], this.autoStepsEnabled = false}): _history = history;
  

@override@JsonKey() final  bool loading;
@override final  String? selectedDate;
@override@JsonKey() final  int selectedSteps;
 final  List<DailySteps> _history;
@override@JsonKey() List<DailySteps> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

@override@JsonKey() final  bool autoStepsEnabled;

/// Create a copy of StepsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StepsStateCopyWith<_StepsState> get copyWith => __$StepsStateCopyWithImpl<_StepsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StepsState&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.selectedDate, selectedDate) || other.selectedDate == selectedDate)&&(identical(other.selectedSteps, selectedSteps) || other.selectedSteps == selectedSteps)&&const DeepCollectionEquality().equals(other.history, _history)&&(identical(other.autoStepsEnabled, autoStepsEnabled) || other.autoStepsEnabled == autoStepsEnabled));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,selectedDate,selectedSteps,const DeepCollectionEquality().hash(_history),autoStepsEnabled);
}

@override
String toString() {
    return 'StepsState(loading: $loading, selectedDate: $selectedDate, selectedSteps: $selectedSteps, history: $history, autoStepsEnabled: $autoStepsEnabled)';
}


}

/// @nodoc
abstract mixin class _$StepsStateCopyWith<$Res> implements $StepsStateCopyWith<$Res> {
  factory _$StepsStateCopyWith(_StepsState value, $Res Function(_StepsState) _then) = __$StepsStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, String? selectedDate, int selectedSteps, List<DailySteps> history, bool autoStepsEnabled
});




}
/// @nodoc
class __$StepsStateCopyWithImpl<$Res>
    implements _$StepsStateCopyWith<$Res> {
  __$StepsStateCopyWithImpl(this._self, this._then);

  final _StepsState _self;
  final $Res Function(_StepsState) _then;

/// Create a copy of StepsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? selectedDate = freezed,Object? selectedSteps = null,Object? history = null,Object? autoStepsEnabled = null,}) {
  return _then(_StepsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,selectedDate: freezed == selectedDate ? _self.selectedDate : selectedDate // ignore: cast_nullable_to_non_nullable
as String?,selectedSteps: null == selectedSteps ? _self.selectedSteps : selectedSteps // ignore: cast_nullable_to_non_nullable
as int,history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<DailySteps>,autoStepsEnabled: null == autoStepsEnabled ? _self.autoStepsEnabled : autoStepsEnabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
