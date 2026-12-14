// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workout_edit_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkoutEditState {

 bool get loading; Workout? get workout; bool get missing;
/// Create a copy of WorkoutEditState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkoutEditStateCopyWith<WorkoutEditState> get copyWith => _$WorkoutEditStateCopyWithImpl<WorkoutEditState>(this as WorkoutEditState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WorkoutEditState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkoutEditState&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&const DeepCollectionEquality().equals(other.workout, _this.workout)&&(identical(other.missing, _this.missing) || other.missing == _this.missing));
}


@override
int get hashCode {
  final _this = this as WorkoutEditState;
  return Object.hash(runtimeType,_this.loading,const DeepCollectionEquality().hash(_this.workout),_this.missing);
}

@override
String toString() {
  final _this = this as WorkoutEditState;
  return 'WorkoutEditState(loading: ${_this.loading}, workout: ${_this.workout}, missing: ${_this.missing})';
}


}

/// @nodoc
abstract mixin class $WorkoutEditStateCopyWith<$Res>  {
  factory $WorkoutEditStateCopyWith(WorkoutEditState value, $Res Function(WorkoutEditState) _then) = _$WorkoutEditStateCopyWithImpl;
@useResult
$Res call({
 bool loading, Workout? workout, bool missing
});




}
/// @nodoc
class _$WorkoutEditStateCopyWithImpl<$Res>
    implements $WorkoutEditStateCopyWith<$Res> {
  _$WorkoutEditStateCopyWithImpl(this._self, this._then);

  final WorkoutEditState _self;
  final $Res Function(WorkoutEditState) _then;

/// Create a copy of WorkoutEditState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? loading = null,Object? workout = freezed,Object? missing = null,}) {
  return _then(WorkoutEditState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,workout: freezed == workout ? _self.workout : workout // ignore: cast_nullable_to_non_nullable
as Workout?,missing: null == missing ? _self.missing : missing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkoutEditState].
extension WorkoutEditStatePatterns on WorkoutEditState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkoutEditState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkoutEditState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkoutEditState value)  $default,){
final _that = this;
switch (_that) {
case _WorkoutEditState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkoutEditState value)?  $default,){
final _that = this;
switch (_that) {
case _WorkoutEditState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool loading,  Workout? workout,  bool missing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkoutEditState() when $default != null:
return $default(_that.loading,_that.workout,_that.missing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool loading,  Workout? workout,  bool missing)  $default,) {final _that = this;
switch (_that) {
case _WorkoutEditState():
return $default(_that.loading,_that.workout,_that.missing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool loading,  Workout? workout,  bool missing)?  $default,) {final _that = this;
switch (_that) {
case _WorkoutEditState() when $default != null:
return $default(_that.loading,_that.workout,_that.missing);case _:
  return null;

}
}

}

/// @nodoc


class _WorkoutEditState implements WorkoutEditState {
  const _WorkoutEditState({this.loading = false, this.workout, this.missing = false});
  

@override@JsonKey() final  bool loading;
@override final  Workout? workout;
@override@JsonKey() final  bool missing;

/// Create a copy of WorkoutEditState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkoutEditStateCopyWith<_WorkoutEditState> get copyWith => __$WorkoutEditStateCopyWithImpl<_WorkoutEditState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkoutEditState&&(identical(other.loading, loading) || other.loading == loading)&&const DeepCollectionEquality().equals(other.workout, workout)&&(identical(other.missing, missing) || other.missing == missing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,loading,const DeepCollectionEquality().hash(workout),missing);
}

@override
String toString() {
    return 'WorkoutEditState(loading: $loading, workout: $workout, missing: $missing)';
}


}

/// @nodoc
abstract mixin class _$WorkoutEditStateCopyWith<$Res> implements $WorkoutEditStateCopyWith<$Res> {
  factory _$WorkoutEditStateCopyWith(_WorkoutEditState value, $Res Function(_WorkoutEditState) _then) = __$WorkoutEditStateCopyWithImpl;
@override @useResult
$Res call({
 bool loading, Workout? workout, bool missing
});




}
/// @nodoc
class __$WorkoutEditStateCopyWithImpl<$Res>
    implements _$WorkoutEditStateCopyWith<$Res> {
  __$WorkoutEditStateCopyWithImpl(this._self, this._then);

  final _WorkoutEditState _self;
  final $Res Function(_WorkoutEditState) _then;

/// Create a copy of WorkoutEditState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? loading = null,Object? workout = freezed,Object? missing = null,}) {
  return _then(_WorkoutEditState(
loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,workout: freezed == workout ? _self.workout : workout // ignore: cast_nullable_to_non_nullable
as Workout?,missing: null == missing ? _self.missing : missing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
