import 'package:material_ui/material_ui.dart';

import 'models/weather_info.dart';
import 'services/outfit_lookbook_service.dart';
import 'services/outfit_recommender.dart';
import 'services/weather_service.dart';
import 'widgets/outfit_illustration.dart';

void main() {
  runApp(
    MyApp(
      weatherService: WeatherService(),
      lookbookService: OutfitLookbookService(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.weatherService, this.lookbookService});

  final WeatherService? weatherService;
  final OutfitLookbookService? lookbookService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오늘의 옷차림 추천',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: WeatherOutfitHomePage(
        weatherService: weatherService ?? WeatherService(),
        lookbookService: lookbookService ?? OutfitLookbookService(),
      ),
    );
  }
}

class WeatherOutfitHomePage extends StatefulWidget {
  const WeatherOutfitHomePage({
    super.key,
    required this.weatherService,
    required this.lookbookService,
  });

  final WeatherService weatherService;
  final OutfitLookbookService lookbookService;

  @override
  State<WeatherOutfitHomePage> createState() => _WeatherOutfitHomePageState();
}

class _WeatherOutfitHomePageState extends State<WeatherOutfitHomePage> {
  final TextEditingController _searchController = TextEditingController();
  final List<CityLocation> _cities = List<CityLocation>.of(
    CityLocation.koreanCities,
  );
  final List<CityLocation> _customCities = [];

  CityLocation _selectedCity = CityLocation.koreanCities.first;
  OutfitGender _selectedGender = OutfitGender.all;
  WeatherInfo? _weather;
  bool _isLoading = true;
  String? _errorMessage;

  bool _isSearching = false;
  bool _hasSearched = false;
  String? _searchErrorMessage;
  List<CityLocation> _searchResults = const [];

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadWeather() async {
    final CityLocation targetCity = _selectedCity;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final WeatherInfo fetched = await widget.weatherService
          .fetchCurrentWeather(targetCity);
      if (!mounted || !_selectedCity.samePlaceAs(targetCity)) return;
      setState(() {
        _weather = fetched;
        _isLoading = false;
        _errorMessage = null;
      });
    } on WeatherFetchException catch (e) {
      if (!mounted || !_selectedCity.samePlaceAs(targetCity)) return;
      setState(() {
        _weather = WeatherInfo.fallback(
          cityName: targetCity.name,
          regionLabel: targetCity.regionLabel,
        );
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted || !_selectedCity.samePlaceAs(targetCity)) return;
      setState(() {
        _weather = WeatherInfo.fallback(
          cityName: targetCity.name,
          regionLabel: targetCity.regionLabel,
        );
        _isLoading = false;
        _errorMessage = WeatherService.defaultErrorMessage;
      });
    }
  }

  Future<void> _searchLocations() async {
    final String query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _hasSearched = true;
        _isSearching = false;
        _searchErrorMessage = '검색할 지역명을 입력해주세요.';
        _searchResults = const [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _hasSearched = true;
      _searchErrorMessage = null;
      _searchResults = const [];
    });

    try {
      final List<CityLocation> results = await widget.weatherService
          .searchLocations(query);
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchResults = results;
        _searchErrorMessage = null;
      });
    } on WeatherFetchException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchResults = const [];
        _searchErrorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchResults = const [];
        _searchErrorMessage = WeatherService.locationSearchErrorMessage;
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
      _hasSearched = false;
      _searchErrorMessage = null;
      _searchResults = const [];
    });
  }

  void _selectCity(CityLocation city) {
    if (_selectedCity.samePlaceAs(city) && !_isLoading) return;
    setState(() {
      _selectedCity = city;
    });
    _loadWeather();
  }

  void _selectSearchedCity(CityLocation city) {
    final CityLocation? existing = _cities.cast<CityLocation?>().firstWhere(
      (c) => c!.samePlaceAs(city),
      orElse: () => null,
    );

    setState(() {
      if (existing == null) {
        _cities.insert(0, city);
        _customCities.add(city);
        _selectedCity = city;
      } else {
        _selectedCity = existing;
      }
      _hasSearched = false;
      _searchErrorMessage = null;
      _searchResults = const [];
    });
    _searchController.clear();
    _loadWeather();
  }

  void _removeCustomCity(CityLocation city) {
    final bool wasSelected = _selectedCity.samePlaceAs(city);
    setState(() {
      _cities.removeWhere((c) => c.samePlaceAs(city));
      _customCities.removeWhere((c) => c.samePlaceAs(city));
      if (wasSelected) {
        _selectedCity = _cities.first;
      }
    });
    if (wasSelected) {
      _loadWeather();
    }
  }

  Future<void> _openExternalSearch(OutfitSearchLink link) async {
    final bool opened = await widget.lookbookService.openSearchLink(link.uri);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('외부 링크를 열지 못했습니다. 잠시 후 다시 시도해주세요.')),
      );
    }
  }

  void _showLookDetailDialog(OutfitLookItem look) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        return Dialog(
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 260,
                  child: OutfitIllustration(
                    kind: look.kind,
                    palette: look.palette,
                    gender: _selectedGender,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        look.styleTag,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        look.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        look.subtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final String item in look.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(item),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('닫기'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final WeatherInfo displayWeather =
        _weather ??
        WeatherInfo.fallback(
          cityName: _selectedCity.name,
          regionLabel: _selectedCity.regionLabel,
        );
    final OutfitRecommendation recommendation = OutfitRecommender.recommend(
      displayWeather,
    );
    final ({List<OutfitLookItem> looks, List<OutfitSearchLink> links})
    lookbook = widget.lookbookService.buildLookbook(
      displayWeather,
      gender: _selectedGender,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('오늘의 옷차림 추천'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _loadWeather,
            tooltip: '새로고침',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: RefreshIndicator(
            onRefresh: _loadWeather,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _RegionSearchCard(
                  controller: _searchController,
                  isSearching: _isSearching,
                  hasSearched: _hasSearched,
                  searchErrorMessage: _searchErrorMessage,
                  searchResults: _searchResults,
                  onChanged: () => setState(() {}),
                  onSearch: _searchLocations,
                  onClear: _clearSearch,
                  onSelectResult: _selectSearchedCity,
                ),
                const SizedBox(height: 12),
                _CitySelector(
                  cities: _cities,
                  customCities: _customCities,
                  selectedCity: _selectedCity,
                  onSelected: _selectCity,
                  onDeleteCustom: _removeCustomCity,
                ),
                const SizedBox(height: 16),
                if (_isLoading && _weather == null)
                  const _LoadingCard()
                else ...[
                  if (_errorMessage != null) ...[
                    _ErrorBanner(
                      message: _errorMessage!,
                      fallbackWeather: displayWeather,
                      isLoading: _isLoading,
                      onRetry: _loadWeather,
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 8),
                          Text('최신 날씨 정보를 확인하고 있습니다...'),
                        ],
                      ),
                    ),
                  _WeatherSummaryCard(weather: displayWeather),
                  const SizedBox(height: 16),
                  _RecommendationSectionCard(
                    title: '추천 옷차림',
                    icon: Icons.checkroom_rounded,
                    subtitle: recommendation.summary,
                    items: recommendation.clothes,
                  ),
                  const SizedBox(height: 16),
                  _OutfitLookbookCard(
                    selectedGender: _selectedGender,
                    onGenderChanged: (OutfitGender gender) {
                      setState(() {
                        _selectedGender = gender;
                      });
                    },
                    looks: lookbook.looks,
                    links: lookbook.links,
                    onTapLook: _showLookDetailDialog,
                    onTapLink: _openExternalSearch,
                  ),
                  const SizedBox(height: 16),
                  _RecommendationSectionCard(
                    title: '추천 준비물',
                    icon: Icons.backpack_rounded,
                    items: recommendation.essentials,
                    footerTip: recommendation.tip,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutfitLookbookCard extends StatelessWidget {
  const _OutfitLookbookCard({
    required this.selectedGender,
    required this.onGenderChanged,
    required this.looks,
    required this.links,
    required this.onTapLook,
    required this.onTapLink,
  });

  final OutfitGender selectedGender;
  final ValueChanged<OutfitGender> onGenderChanged;
  final List<OutfitLookItem> looks;
  final List<OutfitSearchLink> links;
  final ValueChanged<OutfitLookItem> onTapLook;
  final ValueChanged<OutfitSearchLink> onTapLink;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.style_outlined, color: colors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '오늘의 한국 데일리룩 스타일',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '성별을 선택하면 맞춤 코디 구성과 실시간 코디 검색어가 함께 바뀝니다.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<OutfitGender>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment<OutfitGender>(
                  value: OutfitGender.all,
                  label: Text('전체'),
                ),
                ButtonSegment<OutfitGender>(
                  value: OutfitGender.male,
                  label: Text('남성'),
                ),
                ButtonSegment<OutfitGender>(
                  value: OutfitGender.female,
                  label: Text('여성'),
                ),
              ],
              selected: {selectedGender},
              onSelectionChanged: (Set<OutfitGender> selection) {
                onGenderChanged(selection.first);
              },
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 245,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: looks.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (BuildContext context, int index) {
                  final OutfitLookItem look = looks[index];
                  return _LookbookItemTile(
                    look: look,
                    gender: selectedGender,
                    onTap: () => onTapLook(look),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '실시간 한국 최신 코디 사진 보기',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final OutfitSearchLink link in links)
                  FilledButton.tonalIcon(
                    onPressed: () => onTapLink(link),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(link.label),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LookbookItemTile extends StatelessWidget {
  const _LookbookItemTile({
    required this.look,
    required this.gender,
    required this.onTap,
  });

  final OutfitLookItem look;
  final OutfitGender gender;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return SizedBox(
      width: 215,
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    OutfitIllustration(
                      kind: look.kind,
                      palette: look.palette,
                      gender: gender,
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          look.styleTag,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Row(
                        children: [
                          for (final Color color in look.palette)
                            Container(
                              width: 14,
                              height: 14,
                              margin: const EdgeInsets.only(left: 4),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 1.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      look.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      look.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RegionSearchCard extends StatelessWidget {
  const _RegionSearchCard({
    required this.controller,
    required this.isSearching,
    required this.hasSearched,
    required this.searchErrorMessage,
    required this.searchResults,
    required this.onChanged,
    required this.onSearch,
    required this.onClear,
    required this.onSelectResult,
  });

  final TextEditingController controller;
  final bool isSearching;
  final bool hasSearched;
  final String? searchErrorMessage;
  final List<CityLocation> searchResults;
  final VoidCallback onChanged;
  final VoidCallback onSearch;
  final VoidCallback onClear;
  final ValueChanged<CityLocation> onSelectResult;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => onChanged(),
                    onSubmitted: (_) => onSearch(),
                    decoration: InputDecoration(
                      labelText: '지역 직접 검색',
                      hintText: '예: 수원, 강릉, 도쿄, 파리',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: controller.text.isEmpty && !hasSearched
                          ? null
                          : IconButton(
                              onPressed: onClear,
                              tooltip: '검색 지우기',
                              icon: const Icon(Icons.close_rounded),
                            ),
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: isSearching ? null : onSearch,
                  child: const Text('검색'),
                ),
              ],
            ),
            if (isSearching) ...[
              const SizedBox(height: 12),
              const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text('지역을 검색하는 중입니다...'),
                ],
              ),
            ] else if (searchErrorMessage != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.error_outline_rounded, color: colors.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      searchErrorMessage!,
                      style: TextStyle(color: colors.error),
                    ),
                  ),
                  if (controller.text.trim().isNotEmpty)
                    TextButton(onPressed: onSearch, child: const Text('다시 시도')),
                ],
              ),
            ] else if (hasSearched && searchResults.isEmpty) ...[
              const SizedBox(height: 12),
              Text(
                '검색 결과가 없습니다. 다른 지역명이나 영문 도시명으로 검색해 보세요.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ] else if (searchResults.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                '원하는 지역을 선택하세요',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              for (final CityLocation result in searchResults)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.location_on_outlined,
                    color: colors.primary,
                  ),
                  title: Text(result.name),
                  subtitle: result.regionLabel != null
                      ? Text(result.regionLabel!)
                      : null,
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => onSelectResult(result),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CitySelector extends StatelessWidget {
  const _CitySelector({
    required this.cities,
    required this.customCities,
    required this.selectedCity,
    required this.onSelected,
    required this.onDeleteCustom,
  });

  final List<CityLocation> cities;
  final List<CityLocation> customCities;
  final CityLocation selectedCity;
  final ValueChanged<CityLocation> onSelected;
  final ValueChanged<CityLocation> onDeleteCustom;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final CityLocation city in cities)
          if (customCities.any((c) => c.samePlaceAs(city)))
            InputChip(
              label: Text(city.name),
              selected: city.samePlaceAs(selectedCity),
              onSelected: (_) => onSelected(city),
              onDeleted: () => onDeleteCustom(city),
              deleteButtonTooltipMessage: '지역 삭제',
            )
          else
            ChoiceChip(
              label: Text(city.name),
              selected: city.samePlaceAs(selectedCity),
              onSelected: (_) => onSelected(city),
            ),
      ],
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('날씨 정보를 불러오는 중입니다...', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({
    required this.message,
    required this.fallbackWeather,
    required this.isLoading,
    required this.onRetry,
  });

  final String message;
  final WeatherInfo fallbackWeather;
  final bool isLoading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: colors.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: colors.onErrorContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '기본 날씨(${fallbackWeather.formattedTemperature}, ${fallbackWeather.condition.label}) 기준으로 추천을 표시합니다.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onErrorContainer),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: isLoading ? null : onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('다시 시도'),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherSummaryCard extends StatelessWidget {
  const _WeatherSummaryCard({required this.weather});

  final WeatherInfo weather;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final String? apparentTemp = weather.formattedApparentTemperature;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(weather.condition.icon, size: 40, color: colors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              weather.cityName,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (weather.isFallback) ...[
                            const SizedBox(width: 8),
                            Chip(
                              label: const Text('기본값'),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              backgroundColor: colors.surfaceContainerHighest,
                            ),
                          ],
                        ],
                      ),
                      if (weather.regionLabel != null)
                        Text(
                          weather.regionLabel!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      Text(
                        weather.condition.label,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  weather.formattedTemperature,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                if (apparentTemp != null)
                  _MetricChip(
                    icon: Icons.thermostat_rounded,
                    label: '체감온도 $apparentTemp',
                  ),
                if (weather.humidityPercent != null)
                  _MetricChip(
                    icon: Icons.water_drop_outlined,
                    label: '습도 ${weather.humidityPercent}%',
                  ),
                if (weather.windSpeedKmh != null)
                  _MetricChip(
                    icon: Icons.air_rounded,
                    label:
                        '풍속 ${weather.windSpeedKmh!.toStringAsFixed(1)} km/h',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: colors.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _RecommendationSectionCard extends StatelessWidget {
  const _RecommendationSectionCard({
    required this.title,
    required this.icon,
    required this.items,
    this.subtitle,
    this.footerTip,
  });

  final String title;
  final IconData icon;
  final List<String> items;
  final String? subtitle;
  final String? footerTip;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, style: theme.textTheme.bodyLarge),
            ],
            const SizedBox(height: 12),
            for (final String item in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(item, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            if (footerTip != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 18,
                      color: colors.secondary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(footerTip!, style: theme.textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
