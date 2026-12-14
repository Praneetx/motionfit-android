// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'running_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RunningUiState {

 RunningSnapshot get snapshot; bool get connected; bool get finishing; RunningSummary? get summary; RunningScreenError? get error; RunningStopConfirmation? get stopConfirmation; bool get discardConfirmation; RunningEnvironment get environment;
/// Create a copy of RunningUiState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RunningUiStateCopyWith<RunningUiState> get copyWith => _$RunningUiStateCopyWithImpl<RunningUiState>(this as RunningUiState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RunningUiState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RunningUiState&&(identical(other.snapshot, _this.snapshot) || other.snapshot == _this.snapshot)&&(identical(other.connected, _this.connected) || other.connected == _this.connected)&&(identical(other.finishing, _this.finishing) || other.finishing == _this.finishing)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.stopConfirmation, _this.stopConfirmation) || other.stopConfirmation == _this.stopConfirmation)&&(identical(other.discardConfirmation, _this.discardConfirmation) || other.discardConfirmation == _this.discardConfirmation)&&(identical(other.environment, _this.environment) || other.environment == _this.environment));
}


@override
int get hashCode {
  final _this = this as RunningUiState;
  return Object.hash(runtimeType,_this.snapshot,_this.connected,_this.finishing,_this.summary,_this.error,_this.stopConfirmation,_this.discardConfirmation,_this.environment);
}

@override
String toString() {
  final _this = this as RunningUiState;
  return 'RunningUiState(snapshot: ${_this.snapshot}, connected: ${_this.connected}, finishing: ${_this.finishing}, summary: ${_this.summary}, error: ${_this.error}, stopConfirmation: ${_this.stopConfirmation}, discardConfirmation: ${_this.discardConfirmation}, environment: ${_this.environment})';
}


}

/// @nodoc
abstract mixin class $RunningUiStateCopyWith<$Res>  {
  factory $RunningUiStateCopyWith(RunningUiState value, $Res Function(RunningUiState) _then) = _$RunningUiStateCopyWithImpl;
@useResult
$Res call({
 RunningSnapshot snapshot, bool connected, bool finishing, RunningSummary? summary, RunningScreenError? error, RunningStopConfirmation? stopConfirmation, bool discardConfirmation, RunningEnvironment environment
});




}
/// @nodoc
class _$RunningUiStateCopyWithImpl<$Res>
    implements $RunningUiStateCopyWith<$Res> {
  _$RunningUiStateCopyWithImpl(this._self, this._then);

  final RunningUiState _self;
  final $Res Function(RunningUiState) _then;

/// Create a copy of RunningUiState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? snapshot = null,Object? connected = null,Object? finishing = null,Object? summary = freezed,Object? error = freezed,Object? stopConfirmation = freezed,Object? discardConfirmation = null,Object? environment = null,}) {
  return _then(RunningUiState(
snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as RunningSnapshot,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,finishing: null == finishing ? _self.finishing : finishing // ignore: cast_nullable_to_non_nullable
as bool,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RunningSummary?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as RunningScreenError?,stopConfirmation: freezed == stopConfirmation ? _self.stopConfirmation : stopConfirmation // ignore: cast_nullable_to_non_nullable
as RunningStopConfirmation?,discardConfirmation: null == discardConfirmation ? _self.discardConfirmation : discardConfirmation // ignore: cast_nullable_to_non_nullable
as bool,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as RunningEnvironment,
  ));
}

}


/// Adds pattern-matching-related methods to [RunningUiState].
extension RunningUiStatePatterns on RunningUiState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RunningUiState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RunningUiState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RunningUiState value)  $default,){
final _that = this;
switch (_that) {
case _RunningUiState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RunningUiState value)?  $default,){
final _that = this;
switch (_that) {
case _RunningUiState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RunningSnapshot snapshot,  bool connected,  bool finishing,  RunningSummary? summary,  RunningScreenError? error,  RunningStopConfirmation? stopConfirmation,  bool discardConfirmation,  RunningEnvironment environment)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RunningUiState() when $default != null:
return $default(_that.snapshot,_that.connected,_that.finishing,_that.summary,_that.error,_that.stopConfirmation,_that.discardConfirmation,_that.environment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RunningSnapshot snapshot,  bool connected,  bool finishing,  RunningSummary? summary,  RunningScreenError? error,  RunningStopConfirmation? stopConfirmation,  bool discardConfirmation,  RunningEnvironment environment)  $default,) {final _that = this;
switch (_that) {
case _RunningUiState():
return $default(_that.snapshot,_that.connected,_that.finishing,_that.summary,_that.error,_that.stopConfirmation,_that.discardConfirmation,_that.environment);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RunningSnapshot snapshot,  bool connected,  bool finishing,  RunningSummary? summary,  RunningScreenError? error,  RunningStopConfirmation? stopConfirmation,  bool discardConfirmation,  RunningEnvironment environment)?  $default,) {final _that = this;
switch (_that) {
case _RunningUiState() when $default != null:
return $default(_that.snapshot,_that.connected,_that.finishing,_that.summary,_that.error,_that.stopConfirmation,_that.discardConfirmation,_that.environment);case _:
  return null;

}
}

}

/// @nodoc


class _RunningUiState implements RunningUiState {
  const _RunningUiState({this.snapshot = _initialSnapshot, this.connected = false, this.finishing = false, this.summary, this.error, this.stopConfirmation, this.discardConfirmation = false, this.environment = _initialEnvironment});
  

@override@JsonKey() final  RunningSnapshot snapshot;
@override@JsonKey() final  bool connected;
@override@JsonKey() final  bool finishing;
@override final  RunningSummary? summary;
@override final  RunningScreenError? error;
@override final  RunningStopConfirmation? stopConfirmation;
@override@JsonKey() final  bool discardConfirmation;
@override@JsonKey() final  RunningEnvironment environment;

/// Create a copy of RunningUiState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RunningUiStateCopyWith<_RunningUiState> get copyWith => __$RunningUiStateCopyWithImpl<_RunningUiState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RunningUiState&&(identical(other.snapshot, snapshot) || other.snapshot == snapshot)&&(identical(other.connected, connected) || other.connected == connected)&&(identical(other.finishing, finishing) || other.finishing == finishing)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.error, error) || other.error == error)&&(identical(other.stopConfirmation, stopConfirmation) || other.stopConfirmation == stopConfirmation)&&(identical(other.discardConfirmation, discardConfirmation) || other.discardConfirmation == discardConfirmation)&&(identical(other.environment, environment) || other.environment == environment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,snapshot,connected,finishing,summary,error,stopConfirmation,discardConfirmation,environment);
}

@override
String toString() {
    return 'RunningUiState(snapshot: $snapshot, connected: $connected, finishing: $finishing, summary: $summary, error: $error, stopConfirmation: $stopConfirmation, discardConfirmation: $discardConfirmation, environment: $environment)';
}


}

/// @nodoc
abstract mixin class _$RunningUiStateCopyWith<$Res> implements $RunningUiStateCopyWith<$Res> {
  factory _$RunningUiStateCopyWith(_RunningUiState value, $Res Function(_RunningUiState) _then) = __$RunningUiStateCopyWithImpl;
@override @useResult
$Res call({
 RunningSnapshot snapshot, bool connected, bool finishing, RunningSummary? summary, RunningScreenError? error, RunningStopConfirmation? stopConfirmation, bool discardConfirmation, RunningEnvironment environment
});




}
/// @nodoc
class __$RunningUiStateCopyWithImpl<$Res>
    implements _$RunningUiStateCopyWith<$Res> {
  __$RunningUiStateCopyWithImpl(this._self, this._then);

  final _RunningUiState _self;
  final $Res Function(_RunningUiState) _then;

/// Create a copy of RunningUiState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? snapshot = null,Object? connected = null,Object? finishing = null,Object? summary = freezed,Object? error = freezed,Object? stopConfirmation = freezed,Object? discardConfirmation = null,Object? environment = null,}) {
  return _then(_RunningUiState(
snapshot: null == snapshot ? _self.snapshot : snapshot // ignore: cast_nullable_to_non_nullable
as RunningSnapshot,connected: null == connected ? _self.connected : connected // ignore: cast_nullable_to_non_nullable
as bool,finishing: null == finishing ? _self.finishing : finishing // ignore: cast_nullable_to_non_nullable
as bool,summary: freezed == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as RunningSummary?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as RunningScreenError?,stopConfirmation: freezed == stopConfirmation ? _self.stopConfirmation : stopConfirmation // ignore: cast_nullable_to_non_nullable
as RunningStopConfirmation?,discardConfirmation: null == discardConfirmation ? _self.discardConfirmation : discardConfirmation // ignore: cast_nullable_to_non_nullable
as bool,environment: null == environment ? _self.environment : environment // ignore: cast_nullable_to_non_nullable
as RunningEnvironment,
  ));
}


}

// dart format on
