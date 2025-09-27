import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cadastro de Perfil',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const FormValidationScreen(),
    );
  }
}

class FormValidationScreen extends StatefulWidget {
  const FormValidationScreen({super.key});

  @override
  State<FormValidationScreen> createState() => _FormValidationScreenState();
}

class _FormValidationScreenState extends State<FormValidationScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Controladores dos campos
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _idadeController = TextEditingController();

  // Variáveis de estado
  String? _generoSelecionado;
  bool _receberNotificacoes = false;
  bool _termos = false;
  bool _senhaVisivel = false;
  String _nivelExperiencia = 'Iniciante';

  final List<String> _generos = ['Masculino', 'Feminino', 'Outro', 'Prefiro não informar'];
  final List<String> _niveisExperiencia = ['Iniciante', 'Intermediário', 'Avançado', 'Expert'];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nomeController.dispose();
    _emailController.dispose();
    _telefoneController.dispose();
    _idadeController.dispose();
    super.dispose();
  }

  // Validação customizada para nome
  String? _validarNome(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, insira seu nome';
    }
    if (value.length < 2) {
      return 'Nome deve ter pelo menos 2 caracteres';
    }
    if (!RegExp(r'^[a-zA-ZÀ-ÿ\s]+$').hasMatch(value)) {
      return 'Nome deve conter apenas letras';
    }
    return null;
  }

  // Validação de email
  String? _validarEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, insira seu email';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Por favor, insira um email válido';
    }
    return null;
  }

  // Validação de telefone
  String? _validarTelefone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, insira seu telefone';
    }
    if (!RegExp(r'^\(\d{2}\)\s\d{4,5}-\d{4}$').hasMatch(value)) {
      return 'Formato: (11) 99999-9999';
    }
    return null;
  }

  // Validação de idade
  String? _validarIdade(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, insira sua idade';
    }
    final idade = int.tryParse(value);
    if (idade == null) {
      return 'Por favor, insira uma idade válida';
    }
    if (idade < 16 || idade > 120) {
      return 'Idade deve estar entre 16 e 120 anos';
    }
    return null;
  }

  // Formatação de telefone automática
  void _formatarTelefone(String value) {
    final digitos = value.replaceAll(RegExp(r'[^\d]'), '');
    String formatted = '';
    
    if (digitos.length >= 2) {
      formatted += '(${digitos.substring(0, 2)})';
      if (digitos.length > 2) {
        formatted += ' ';
        if (digitos.length <= 6) {
          formatted += digitos.substring(2);
        } else {
          formatted += '${digitos.substring(2, digitos.length > 7 ? 7 : digitos.length)}';
          if (digitos.length > 7) {
            formatted += '-${digitos.substring(7, digitos.length > 11 ? 11 : digitos.length)}';
          }
        }
      }
    } else {
      formatted = digitos;
    }

    _telefoneController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  void _submeterFormulario() {
    if (_formKey.currentState!.validate()) {
      if (!_termos) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Você deve aceitar os termos e condições'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // Simular envio
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('✅ Sucesso!'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Perfil cadastrado com sucesso!'),
                const SizedBox(height: 16),
                Text('Nome: ${_nomeController.text}'),
                Text('Email: ${_emailController.text}'),
                Text('Telefone: ${_telefoneController.text}'),
                Text('Idade: ${_idadeController.text} anos'),
                Text('Gênero: ${_generoSelecionado ?? "Não informado"}'),
                Text('Nível: $_nivelExperiencia'),
                Text('Notificações: ${_receberNotificacoes ? "Ativadas" : "Desativadas"}'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _limparFormulario();
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }
  }

  void _limparFormulario() {
    _formKey.currentState!.reset();
    _nomeController.clear();
    _emailController.clear();
    _telefoneController.clear();
    _idadeController.clear();
    setState(() {
      _generoSelecionado = null;
      _receberNotificacoes = false;
      _termos = false;
      _nivelExperiencia = 'Iniciante';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cadastro de Perfil'),
        elevation: 0,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.teal.shade50,
                Colors.white,
              ],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: [Colors.teal.shade400, Colors.teal.shade600],
                        ),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.person_add,
                            size: 48,
                            color: Colors.white,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Crie seu Perfil',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Preencha os dados abaixo',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Campos do formulário
                  _buildTextField(
                    controller: _nomeController,
                    label: 'Nome Completo',
                    icon: Icons.person,
                    validator: _validarNome,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email,
                    validator: _validarEmail,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _telefoneController,
                    label: 'Telefone',
                    icon: Icons.phone,
                    validator: _validarTelefone,
                    keyboardType: TextInputType.phone,
                    onChanged: _formatarTelefone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(11),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildTextField(
                    controller: _idadeController,
                    label: 'Idade',
                    icon: Icons.cake,
                    validator: _validarIdade,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Dropdown Gênero
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Gênero',
                      prefixIcon: const Icon(Icons.people),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                    ),
                    value: _generoSelecionado,
                    items: _generos.map((String genero) {
                      return DropdownMenuItem<String>(
                        value: genero,
                        child: Text(genero),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _generoSelecionado = newValue;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Slider Nível de Experiência
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.trending_up, color: Colors.teal),
                              const SizedBox(width: 8),
                              Text(
                                'Nível de Experiência: $_nivelExperiencia',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _niveisExperiencia.indexOf(_nivelExperiencia).toDouble(),
                            min: 0,
                            max: 3,
                            divisions: 3,
                            onChanged: (double value) {
                              setState(() {
                                _nivelExperiencia = _niveisExperiencia[value.round()];
                              });
                            },
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: _niveisExperiencia.map((nivel) {
                              return Text(
                                nivel,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Switches
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Receber Notificações'),
                          subtitle: const Text('Receber emails e notificações push'),
                          value: _receberNotificacoes,
                          onChanged: (bool value) {
                            setState(() {
                              _receberNotificacoes = value;
                            });
                          },
                          secondary: const Icon(Icons.notifications),
                        ),
                        CheckboxListTile(
                          title: const Text('Aceito os termos e condições'),
                          subtitle: const Text('Li e concordo com os termos'),
                          value: _termos,
                          onChanged: (bool? value) {
                            setState(() {
                              _termos = value ?? false;
                            });
                          },
                          secondary: const Icon(Icons.gavel),
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botões de ação
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _limparFormulario,
                          icon: const Icon(Icons.clear),
                          label: const Text('Limpar'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: _submeterFormulario,
                          icon: const Icon(Icons.save),
                          label: const Text('Cadastrar'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.teal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    Function(String)? onChanged,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        errorStyle: const TextStyle(fontSize: 12),
      ),
      validator: validator,
      keyboardType: keyboardType,
      onChanged: onChanged,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
    );
  }
}