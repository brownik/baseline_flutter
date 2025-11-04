sealed class ResultState<T> {
  const ResultState();

  factory ResultState.UnInitialize() => UnInitialize<T>();

  factory ResultState.Loading() => Loading();

  factory ResultState.Success(T data) => Success(data);

  factory ResultState.Error([dynamic error]) => Error(error);

  factory ResultState.Finish() => Finish();
}

class UnInitialize<T> extends ResultState<T> {
  const UnInitialize();
}

class Loading<T> extends ResultState<T> {
  const Loading();
}

class Success<T> extends ResultState<T> {
  final T data;

  const Success(this.data);
}

class Error<T> extends ResultState<T> {
  final dynamic error;

  const Error([this.error]);
}

class Finish<T> extends ResultState<T> {
  const Finish();
}
