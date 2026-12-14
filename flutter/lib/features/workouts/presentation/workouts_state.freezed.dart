// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workouts_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkoutsState {

 bool get loading; List<Workout> get workouts; String? get errorMessage;
/// Create a copy of WorkoutsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutsStateCopyWith<WorkoutsState> get copyWith => _$WorkoutsStateCopyWithImpl<WorkoutsState>(this as WorkoutsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkoutsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutsState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&const DeepCollectionEquality().equals(other.workouts, _this.workouts)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage));
}


@override
int get hashCode {
  final _this = this as WorkoutsState;
  return Object.hash(runtimeType,_this.loading,const DeepCollectionEquality().hash(_this.workouts),_this.errorMessage);
}

@override
String toString() {
  final _this = this as WorkoutsState;
  return 'WorkoutsState(loading: ${_this.loading}, workouts: ${_this.workouts}, errorMessage: ${_this.errorMessage})';
}


}

/// @nodoc
abstract mixin class $WorkoutsStateCopyWith<$Res>  {
  factory $WorkoutsStateCopyWith(WorkoutsState value, $Res Function(WorkoutsState) _then) = _$WorkoutsStateCopyWithImpl;
@useResult
$Res call({
 bool loading, List<Workout> workouts, String? errorMessage
});




}
/// @nodoc
class _$WorkoutsStateCopyWithImpl<$Res>
    implements $WorkoutsStateCopyWith<$Res> {
  _$WorkoutsStateCopyWithImpl(this._self, this._then);

  final WorkoutsState _self;
  final $Res Function(WorkoutsState) _then;

/// Create a copy of WorkoutsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? workouts = null,Object? errorMessage = freezed,}) {
  return _then(WorkoutsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,workouts: null == workouts ? _self.workouts : workouts // ignore: cast_nullable_to_non_nullable
as List<Workout>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutsState].
extension WorkoutsStatePatterns on WorkoutsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutsState value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutsState value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  List<Workout> workouts,  String? errorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutsState() when $default != null:
return $default(_that.loading,_that.workouts,_that.errorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  List<Workout> workouts,  String? errorMessage)  $default,) {final _that = this;
switch (_that) {
case _WorkoutsState():
return $default(_that.loading,_that.workouts,_that.errorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  List<Workout> workouts,  String? errorMessage)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutsState() when $default != null:
return $default(_that.loading,_that.workouts,_that.errorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutsState implements WorkoutsState {
  const _WorkoutsState({this.loading = true,  List<Workout> workouts = const <Workout>[], this.errorMessage}): _workouts = workouts;
  

@override@JsonKey() final  bool loading;
 final  List<Workout> _workouts;
@override@JsonKey() List<Workout> get workouts {
  if (_workouts is EqualUnmodifiableListView) return _workouts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_workouts);
}

@override final  String? errorMessage;

/// Create a copy of WorkoutsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutsStateCopyWith<_WorkoutsState> get copyWith => __$WorkoutsStateCopyWithImpl<_WorkoutsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutsState&&(identical(other.loading, loading) || other.loading == loading)&&const DeepCollectionEquality().equals(other.workouts, _workouts)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,const DeepCollectionEquality().hash(_workouts),errorMessage);
}

@override
String toString() {
    return 'WorkoutsState(loading: $loading, workouts: $workouts, errorMessage: $errorMessage)';
}


}

/// @nodoc
abstract mixin class _$WorkoutsStateCopyWith<$Res> implements $WorkoutsStateCopyWith<$Res> {
  factory _$WorkoutsStateCopyWith(_WorkoutsState value, $Res Function(_WorkoutsState) _then) = __$WorkoutsStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, List<Workout> workouts, String? errorMessage
});




}
/// @nodoc
class __$WorkoutsStateCopyWithImpl<$Res>
    implements _$WorkoutsStateCopyWith<$Res> {
  __$WorkoutsStateCopyWithImpl(this._self, this._then);

  final _WorkoutsState _self;
  final $Res Function(_WorkoutsState) _then;

/// Create a copy of WorkoutsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? workouts = null,Object? errorMessage = freezed,}) {
  return _then(_WorkoutsState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,workouts: null == workouts ? _self._workouts : workouts // ignore: cast_nullable_to_non_nullable
as List<Workout>,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
