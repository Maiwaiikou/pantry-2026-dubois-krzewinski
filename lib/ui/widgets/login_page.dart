import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pantry/blocs/auth_cubit.dart';
import 'package:pantry/ui/widgets/login_form.dart';

class LoginPage extends StatelessWidget {
   const LoginPage({super.key});

   @override
   Widget build(BuildContext context) {
     return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion'),
      ),
       body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state){
          if(state.isSignedIn){
            context.go('/');
          }
        },
        builder: (context, state){
          final isBusy = state.isSigningIn;
          String? errorMsg;
          if(state.error != null){
            errorMsg = state.error!; 
          }
          return Center(
            child: LoginForm(
              busy: isBusy,
              errorText: errorMsg,
              onSubmit: (email, password) async {
                await context.read<AuthCubit>().signIn(email, password);
              },
            ),
          );
        }
       )
     );
   }
 }
 
