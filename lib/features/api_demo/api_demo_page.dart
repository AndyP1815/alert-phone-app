import 'package:material_ui/material_ui.dart';

import '../../core/network/api_exceptions.dart';
import '../../core/network/api_response.dart';
import '../../data/models/authenticated_user.dart';
import '../../data/models/paged_posts.dart';
import '../../data/models/post.dart';
import '../../data/repositories/post_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/auth_service.dart';

class ApiDemoPage extends StatefulWidget {
  const ApiDemoPage({
    super.key,
    required this.postRepository,
    required this.userRepository,
    required this.authService,
  });

  final PostRepository postRepository;
  final UserRepository userRepository;
  final AuthService authService;

  @override
  State<ApiDemoPage> createState() => _ApiDemoPageState();
}

class _ApiDemoPageState extends State<ApiDemoPage> {
  final TextEditingController _searchController = TextEditingController(
    text: 'love',
  );

  bool _isBusy = false;
  bool _isAuthenticated = false;
  String? _statusMessage;
  ApiException? _error;
  PagedPosts? _pagedPosts;
  Post? _createdPost;
  Post? _requestedPost;
  AuthenticatedUser? _user;

  @override
  void initState() {
    super.initState();
    _loadSessionState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSessionState() async {
    try {
      final hasSession = await widget.authService.hasSession();
      if (!mounted) {
        return;
      }
      setState(() => _isAuthenticated = hasSession);
    } catch (_) {
      // Secure storage availability is surfaced when an action is attempted.
    }
  }

  Future<void> _execute<T>(
    Future<ApiResponse<T>> Function() request, {
    required String successMessage,
    void Function(T data)? onSuccess,
  }) async {
    if (_isBusy) {
      return;
    }

    setState(() {
      _isBusy = true;
      _error = null;
      _statusMessage = null;
    });

    final response = await request();
    if (!mounted) {
      return;
    }

    switch (response) {
      case ApiSuccess<T>(:final data):
        onSuccess?.call(data);
        if (!mounted) {
          return;
        }
        setState(() {
          _isBusy = false;
          _statusMessage = successMessage;
        });
      case ApiFailure<T>(:final error):
        setState(() {
          _isBusy = false;
          _error = error;
        });
    }
  }

  Future<void> _loadPosts() {
    return _execute(
      () => widget.postRepository.fetchPosts(limit: 5),
      successMessage: 'Loaded posts with a GET request.',
      onSuccess: (data) {
        _pagedPosts = data;
        _createdPost = null;
        _requestedPost = null;
      },
    );
  }

  Future<void> _searchPosts() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _error = const ValidationException(
          message: 'Enter a search query first.',
        );
        _statusMessage = null;
      });
      return Future.value();
    }

    return _execute(
      () => widget.postRepository.searchPosts(query: query),
      successMessage: 'Loaded posts with query parameters.',
      onSuccess: (data) {
        _pagedPosts = data;
        _createdPost = null;
        _requestedPost = null;
      },
    );
  }

  Future<void> _loadSinglePost() {
    return _execute(
      () => widget.postRepository.fetchPost(1),
      successMessage: 'Loaded a single post with a GET request.',
      onSuccess: (data) {
        _requestedPost = data;
        _createdPost = null;
      },
    );
  }

  Future<void> _createPost() {
    return _execute(
      () => widget.postRepository.createPost(
        title: 'API foundation demo',
        body: 'Created from the Flutter API demo screen.',
        userId: 1,
      ),
      successMessage: 'Created a post with a JSON POST body.',
      onSuccess: (data) {
        _createdPost = data;
        _requestedPost = null;
      },
    );
  }

  Future<void> _triggerNotFound() {
    return _execute(
      () => widget.postRepository.fetchPost(999999),
      successMessage: 'Unexpected success.',
    );
  }

  Future<void> _fetchCurrentUser() {
    return _execute(
      () => widget.userRepository.fetchCurrentUser(),
      successMessage: 'Authenticated request succeeded.',
      onSuccess: (data) => _user = data,
    );
  }

  Future<void> _signIn() async {
    if (_isBusy) {
      return;
    }

    final credentials = await showDialog<_LoginCredentials>(
      context: context,
      builder: (_) => const _LoginDialog(),
    );
    if (credentials == null || !mounted) {
      return;
    }

    await _execute(
      () => widget.authService.login(
        username: credentials.username,
        password: credentials.password,
      ),
      successMessage: 'Signed in. Tokens were stored in secure storage.',
      onSuccess: (_) {
        _isAuthenticated = true;
        _user = null;
      },
    );
  }

  Future<void> _signOut() async {
    if (_isBusy) {
      return;
    }

    setState(() {
      _isBusy = true;
      _error = null;
      _statusMessage = null;
    });

    try {
      await widget.authService.logout();
      if (!mounted) {
        return;
      }
      setState(() {
        _isBusy = false;
        _isAuthenticated = false;
        _user = null;
        _statusMessage = 'Signed out. Stored tokens were removed.';
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isBusy = false;
        _error = const UnexpectedApiException(
          message: 'Could not clear the stored session. Try again.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('API Demo')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              children: [
                Text(
                  'API foundation demo',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Development-only example. Requests go through '
                  'ApiClient and repositories. Token refresh stays disabled '
                  'until a backend-specific strategy is injected.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: Icon(
                      _isAuthenticated
                          ? Icons.lock_outline
                          : Icons.lock_open_outlined,
                    ),
                    title: Text(
                      _isAuthenticated ? 'Session active' : 'No active session',
                    ),
                    subtitle: Text(
                      _isAuthenticated
                          ? 'Authenticated requests include a Bearer token.'
                          : 'Sign in to test the authenticated request.',
                    ),
                    trailing: _isAuthenticated
                        ? TextButton(
                            onPressed: _isBusy ? null : _signOut,
                            child: const Text('Sign out'),
                          )
                        : FilledButton.tonal(
                            onPressed: _isBusy ? null : _signIn,
                            child: const Text('Sign in'),
                          ),
                  ),
                ),
                if (_isBusy) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
                if (_statusMessage != null) ...[
                  const SizedBox(height: 16),
                  _InfoBanner(
                    message: _statusMessage!,
                    icon: Icons.check_circle_outline,
                    background: colors.secondaryContainer,
                    foreground: colors.onSecondaryContainer,
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  _ErrorBanner(error: _error!),
                ],
                const SizedBox(height: 20),
                _DemoSection(
                  title: 'GET request',
                  description: 'Fetch a list of posts from the API.',
                  child: OutlinedButton.icon(
                    onPressed: _isBusy ? null : _loadPosts,
                    icon: const Icon(Icons.list_alt_outlined),
                    label: const Text('Load posts'),
                  ),
                ),
                const SizedBox(height: 12),
                _DemoSection(
                  title: 'Query parameters',
                  description: 'Search posts using the q query parameter.',
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _searchPosts(),
                          decoration: const InputDecoration(
                            labelText: 'Search query',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: _isBusy ? null : _searchPosts,
                        child: const Text('Search'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _DemoSection(
                  title: 'POST request',
                  description: 'Send a JSON request body to create a post.',
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _isBusy ? null : _createPost,
                        icon: const Icon(Icons.add_outlined),
                        label: const Text('Create post'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isBusy ? null : _loadSinglePost,
                        icon: const Icon(Icons.article_outlined),
                        label: const Text('Load post 1'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isBusy ? null : _triggerNotFound,
                        icon: const Icon(Icons.error_outline),
                        label: const Text('Trigger 404'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _DemoSection(
                  title: 'Authenticated request',
                  description:
                      'The Authorization header is added automatically after '
                      'sign-in.',
                  child: FilledButton.icon(
                    onPressed: _isBusy ? null : _fetchCurrentUser,
                    icon: const Icon(Icons.person_outline),
                    label: const Text('Fetch current user'),
                  ),
                ),
                if (_pagedPosts != null) ...[
                  const SizedBox(height: 24),
                  _PostsSection(posts: _pagedPosts!),
                ],
                if (_requestedPost != null || _createdPost != null) ...[
                  const SizedBox(height: 24),
                  _SinglePostSection(
                    title: _createdPost != null
                        ? 'Created post'
                        : 'Requested post',
                    post: _createdPost ?? _requestedPost!,
                  ),
                ],
                if (_user != null) ...[
                  const SizedBox(height: 24),
                  _UserSection(user: _user!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginCredentials {
  const _LoginCredentials({required this.username, required this.password});

  final String username;
  final String password;
}

class _LoginDialog extends StatefulWidget {
  const _LoginDialog();

  @override
  State<_LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<_LoginDialog> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool get _canSubmit =>
      _usernameController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(_onChanged);
    _passwordController.addListener(_onChanged);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  void _submit() {
    if (!_canSubmit) {
      return;
    }
    Navigator.of(context).pop(
      _LoginCredentials(
        username: _usernameController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sign in'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _usernameController,
            autofocus: true,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Username'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _passwordController,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Use credentials for the API configured in this environment. '
            'Passwords and tokens are never logged or stored in shared '
            'preferences.',
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          child: const Text('Sign in'),
        ),
      ],
    );
  }
}

class _DemoSection extends StatelessWidget {
  const _DemoSection({
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({
    required this.message,
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final String message;
  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: TextStyle(color: foreground)),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.error});

  final ApiException error;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, color: colors.onErrorContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  error.message,
                  style: TextStyle(
                    color: colors.onErrorContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (error.fieldErrors.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final entry in error.fieldErrors.entries)
              Padding(
                padding: const EdgeInsets.only(left: 34, bottom: 4),
                child: Text(
                  '${entry.key}: ${entry.value.join(', ')}',
                  style: TextStyle(color: colors.onErrorContainer),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _PostsSection extends StatelessWidget {
  const _PostsSection({required this.posts});

  final PagedPosts posts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Posts (${posts.posts.length} of ${posts.total})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final post in posts.posts)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(
                      post.body,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const Divider(height: 20),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SinglePostSection extends StatelessWidget {
  const _SinglePostSection({required this.title, required this.post});

  final String title;
  final Post post;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Text(post.title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(post.body, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              'Post ID: ${post.id} | User ID: ${post.userId}',
              style: theme.textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _UserSection extends StatelessWidget {
  const _UserSection({required this.user});

  final AuthenticatedUser user;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.verified_user_outlined),
        title: Text(user.displayName),
        subtitle: Text('${user.username} | ${user.email}'),
      ),
    );
  }
}
