import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/weather_model.dart';
import '../repo/weather_repository.dart';
import '../repo/firestore_service.dart';

abstract class WeatherEvent {}

class SearchWeatherEvent extends WeatherEvent {
  final String cityName;
  SearchWeatherEvent(this.cityName);
}

class LoadFavoriteCitiesEvent extends WeatherEvent {}

class AddFavoriteCityEvent extends WeatherEvent {
  final Weather weather;
  AddFavoriteCityEvent(this.weather);
}

class RemoveFavoriteCityEvent extends WeatherEvent {
  final String cityName;
  RemoveFavoriteCityEvent(this.cityName);
}

class LoadWeatherHistoryEvent extends WeatherEvent {}

class GetForecastEvent extends WeatherEvent {
  final String cityName;
  GetForecastEvent(this.cityName);
}

abstract class WeatherState {}

class WeatherInitial extends WeatherState {}

class WeatherLoading extends WeatherState {}

class WeatherLoaded extends WeatherState {
  final Weather weather;
  final bool isFavorite;
  WeatherLoaded(this.weather, {this.isFavorite = false});
}

class FavoriteCitiesLoaded extends WeatherState {
  final List<Weather> cities;
  FavoriteCitiesLoaded(this.cities);
}

class WeatherHistoryLoaded extends WeatherState {
  final List<Weather> history;
  WeatherHistoryLoaded(this.history);
}

class ForecastLoaded extends WeatherState {
  final List<ForecastDay> forecast;
  ForecastLoaded(this.forecast);
}

class WeatherError extends WeatherState {
  final String message;
  WeatherError(this.message);
}

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final WeatherRepository _weatherRepository = WeatherRepository();
  final FirestoreService _firestoreService = FirestoreService();

  WeatherBloc() : super(WeatherInitial()) {
    on<SearchWeatherEvent>(_onSearchWeather);
    on<LoadFavoriteCitiesEvent>(_onLoadFavoriteCities);
    on<AddFavoriteCityEvent>(_onAddFavoriteCity);
    on<RemoveFavoriteCityEvent>(_onRemoveFavoriteCity);
    on<LoadWeatherHistoryEvent>(_onLoadWeatherHistory);
    on<GetForecastEvent>(_onGetForecast);
  }

  Future<void> _onSearchWeather(
    SearchWeatherEvent event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    try {
      final weather = await _weatherRepository.getWeatherByCity(event.cityName);
      await _firestoreService.saveCurrentWeather(weather);
      await _firestoreService.addToHistory(weather);

      final favorites = await _firestoreService.getFavoriteCities();
      final isFavorite =
          favorites.any((w) => w.city.toLowerCase() == weather.city.toLowerCase());

      emit(WeatherLoaded(weather, isFavorite: isFavorite));
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }

  Future<void> _onLoadFavoriteCities(
    LoadFavoriteCitiesEvent event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    try {
      final cities = await _firestoreService.getFavoriteCities();
      emit(FavoriteCitiesLoaded(cities));
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }

  Future<void> _onAddFavoriteCity(
    AddFavoriteCityEvent event,
    Emitter<WeatherState> emit,
  ) async {
    try {
      await _firestoreService.addFavoriteCity(event.weather);
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }

  Future<void> _onRemoveFavoriteCity(
    RemoveFavoriteCityEvent event,
    Emitter<WeatherState> emit,
  ) async {
    try {
      await _firestoreService.removeFavoriteCity(event.cityName);
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }

  Future<void> _onLoadWeatherHistory(
    LoadWeatherHistoryEvent event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    try {
      final history = await _firestoreService.getWeatherHistory();
      emit(WeatherHistoryLoaded(history));
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }

  Future<void> _onGetForecast(
    GetForecastEvent event,
    Emitter<WeatherState> emit,
  ) async {
    emit(WeatherLoading());
    try {
      final forecast = await _weatherRepository.getForecast(event.cityName);
      emit(ForecastLoaded(forecast));
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }
}
