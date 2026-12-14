// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progress_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProgressState {

 bool get loading; List<DayActivity> get series; FitnessGoal? get goal; List<DailySteps> get stepHistory; String? get errorMessage;
/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgressStateCopyWith<ProgressState> get copyWith => _$ProgressStateCopyWithImpl<ProgressState>(this as ProgressState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProgressState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgressState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&const DeepCollectionEquality().equals(other.series, _this.series)&&(identical(other.goal, _this.goal) || other.goal == _this.goal)&&const DeepCollectionEquality().equals(other.stepHistory, _this.stepHistory)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as ProgressState;
  return Object.hash(runtimeType,_this.loading,const DeepCollectionEquality().hash(_this.series),_this.goal,const DeepCollectionEquality().hash(_this.stepHistory),_this.errorMessage);
}

@override
String toString() {
  final _this = this as ProgressState;
  return 'ProgressState(loading: ${_this.loading}, series: ${_this.series}, goal: ${_this.goal}, stepHistory: ${_this.stepHistory}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $ProgressStateCopyWith<$Res>  {
  factory $ProgressStateCopyWith(ProgressState value, $Res Function(ProgressState) _then) = _$ProgressStateCopyWithImpl;
@useResult
$Res call({
 bool loading, List<DayActivity> series, FitnessGoal? goal, List<DailySteps> stepHistory, String? errorMessage
});




}
/// @nodoc
class _$ProgressStateCopyWithImpl<$Res>
    implements $ProgressStateCopyWith<$Res> {
  _$ProgressStateCopyWithImpl(this._self, this._then);

  final ProgressState _self;
  final $Res Function(ProgressState) _then;

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? series = null,Object? goal = freezed,Object? stepHistory = null,Object? errorMessage = freezed,}) {
  return _then(ProgressState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,series: null == series ? _self.series : series // ignore: cast_nullable_to_non_nullable
as List<DayActivity>,goal: freezed == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as FitnessGoal?,stepHistory: null == stepHistory ? _self.stepHistory : stepHistory // ignore: cast_nullable_to_non_nullable
as List<DailySteps>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProgressState].
extension ProgressStatePatterns on ProgressState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgressState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgressState value)  $default,){
final _that = this;
switch (_that) {
case _ProgressState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgressState value)?  $default,){
final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  List<DayActivity> series,  FitnessGoal? goal,  List<DailySteps> stepHistory,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
return $default(_that.loading,_that.series,_that.goal,_that.stepHistory,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  List<DayActivity> series,  FitnessGoal? goal,  List<DailySteps> stepHistory,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _ProgressState():
return $default(_that.loading,_that.series,_that.goal,_that.stepHistory,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  List<DayActivity> series,  FitnessGoal? goal,  List<DailySteps> stepHistory,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _ProgressState() when $default != null:
return $default(_that.loading,_that.series,_that.goal,_that.stepHistory,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _ProgressState implements ProgressState {
  const _ProgressState({this.loading = true,  List<DayActivity> series = const <DayActivity>[], this.goal,  List<DailySteps> stepHistory = const <DailySteps>[], this.errorMessage}): _series = series,_stepHistory = stepHistory;
  

@override@JsonKey() final  bool loading;
 final  List<DayActivity> _series;
@override@JsonKey() List<DayActivity> get series {
  if (_series is EqualUnmodifiableListView) return _series;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_series);
}

@override final  FitnessGoal? goal;
 final  List<DailySteps> _stepHistory;
@override@JsonKey() List<DailySteps> get stepHistory {
  if (_stepHistory is EqualUnmodifiableListView) return _stepHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stepHistory);
}

@override final  String? errorMessage;

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgressStateCopyWith<_ProgressState> get copyWith => __$ProgressStateCopyWithImpl<_ProgressState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgressState&&(identical(other.loading, loading) || other.loading == loading)&&const DeepCollectionEquality().equals(other.series, _series)&&(identical(other.goal, goal) || other.goal == goal)&&const DeepCollectionEquality().equals(other.stepHistory, _stepHistory)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,const DeepCollectionEquality().hash(_series),goal,const DeepCollectionEquality().hash(_stepHistory),errorMessage);
}

@override
String toString() {
    return 'ProgressState(loading: $loading, series: $series, goal: $goal, stepHistory: $stepHistory, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$ProgressStateCopyWith<$Res> implements $ProgressStateCopyWith<$Res> {
  factory _$ProgressStateCopyWith(_ProgressState value, $Res Function(_ProgressState) _then) = __$ProgressStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, List<DayActivity> series, FitnessGoal? goal, List<DailySteps> stepHistory, String? errorMessage
});




}
/// @nodoc
class __$ProgressStateCopyWithImpl<$Res>
    implements _$ProgressStateCopyWith<$Res> {
  __$ProgressStateCopyWithImpl(this._self, this._then);

  final _ProgressState _self;
  final $Res Function(_ProgressState) _then;

/// Create a copy of ProgressState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? series = null,Object? goal = freezed,Object? stepHistory = null,Object? errorMessage = freezed,}) {
  return _then(_ProgressState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,series: null == series ? _self._series : series // ignore: cast_nullable_to_non_nullable
as List<DayActivity>,goal: freezed == goal ? _self.goal : goal // ignore: cast_nullable_to_non_nullable
as FitnessGoal?,stepHistory: null == stepHistory ? _self._stepHistory : stepHistory // ignore: cast_nullable_to_non_nullable
as List<DailySteps>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
