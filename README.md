# Thème sombre AMOLED avec un fond noir rgb(0,0,0) pour Visual Studio Code

## Description

Ce thème est basé sur les thèmes de l'extension GitHub Theme de Visual Studio Code.

Il a été créé pour les écrans AMOLED afin de réduire la consommation d'énergie, pour être plus agréable à l'œil et pour avoir des commentaires bien plus visibles que la plupart des autres thèmes.

Si les couleurs ne vous conviennent pas, vous pouvez les modifier dans le fichier `Themes/dark-perso.json` puis relancer le script d'installation (ou reconstruire le paquet `.deb`) pour mettre à jour le thème dans votre IDE.

## Prévisualisation

### Règle générale

Ces règles s'appliquent à tous les langages.

- Fond : `noir`
- Mot clé et type primitif : `Rouge`
- Commentaire : `Vert`
- Texte simple et ponctuation : `Blanc`
- Fonction : `Violet`
- Variable : `Jaune`
- Constante et texte entre quote : `Bleu`
- Type personnalisé / objet / commande : `Orange`
- Erreur : `Soulignement rouge`

### Exemple de code java et shell

![Préview java](./Images_readme/exemple_code_java.png)
![Préview shell](./Images_readme/exemple_code_shell.png)

## Fonctionnement

Le thème est installé comme une petite extension Visual Studio Code indépendante (`florobart.github-dark-perso`), qui déclare l'extension GitHub Theme (`GitHub.github-vscode-theme`) comme dépendance : Visual Studio Code l'installe automatiquement si elle est absente.

Le thème n'est donc plus copié à l'intérieur de l'extension GitHub Theme, et il n'est plus effacé à chaque mise à jour de celle-ci.

Le script `build.sh` construit les fichiers d'installation dans le dossier `dist/` :

- `github-dark-perso-<version>.vsix` : l'extension, installable sur n'importe quel système avec `code --install-extension` ;
- `vscode-theme-github-dark-perso_<version>_all.deb` : le paquet Debian / Ubuntu, qui installe cette extension.

## Installation sur Debian / Ubuntu avec le paquet `.deb` (recommandé)

- Cloner le répertoire GitHub puis construire le paquet (nécessite `python3` et `dpkg-deb`, installés par défaut sur Debian / Ubuntu) :

  ```shell
  git clone https://github.com/FloRobart/Themes_for_vsCode.git
  cd Themes_for_vsCode
  ./build.sh
  ```

- Installer le paquet :

  ```shell
  sudo apt install ./dist/vscode-theme-github-dark-perso_*_all.deb
  ```

  Le paquet :
  - installe Visual Studio Code avec snap s'il n'est pas déjà installé ;
  - installe le thème (et l'extension GitHub Theme si elle est absente) dans chaque profil Visual Studio Code de l'utilisateur qui lance l'installation et de chaque utilisateur local qui utilise déjà Visual Studio Code.

- Relancer Visual Studio Code
- Choisir le thème nommé `GitHub Dark Perso` avec `Ctrl+K Ctrl+T` (ou `Fichier > Préférences > Thème > Thème de couleur`)

Pour désinstaller le thème (Visual Studio Code et l'extension GitHub Theme sont conservés) :

```shell
sudo apt remove vscode-theme-github-dark-perso
```

## Installation sur Linux (autres distributions, testé sur Ubuntu 20.04 et ultérieur et sur Debian 12)

### Avec le script d'installation

- Cloner le répertoire GitHub :

  ```shell
  git clone https://github.com/FloRobart/Themes_for_vsCode.git
  ```

- Rendre le script exécutable :

  ```shell
  chmod +x Themes_for_vsCode/installateur.sh
  ```

- Exécuter le script (nécessite `python3`) :

  ```shell
  ./Themes_for_vsCode/installateur.sh
  ```

- Relancer Visual Studio Code
- Choisir le thème nommé `GitHub Dark Perso` avec `Ctrl+K Ctrl+T`
- Une fois le script exécuté, vous pouvez supprimer le répertoire `Themes_for_vsCode` cloné précédemment

### Manuellement

- Cloner le répertoire GitHub et construire l'extension :

  ```shell
  git clone https://github.com/FloRobart/Themes_for_vsCode.git
  cd Themes_for_vsCode
  ./build.sh vsix
  ```

- Installer l'extension (Visual Studio Code installe aussi l'extension GitHub Theme si elle est absente) :

  ```shell
  code --install-extension dist/github-dark-perso-*.vsix
  ```

  Cette commande n'installe le thème que dans le profil par défaut : si vous utilisez des profils Visual Studio Code, ajoutez `--profile "<nom du profil>"` pour chacun (le script d'installation le fait automatiquement).

- Relancer Visual Studio Code
- Choisir le thème nommé `GitHub Dark Perso` avec `Ctrl+K Ctrl+T`
- Une fois le thème choisi, vous pouvez supprimer le répertoire `Themes_for_vsCode` cloné précédemment

## Installation sur Windows (testé sur Windows 11)

### Avec le script d'installation

- Cloner le répertoire GitHub :

  ```batch
  git clone https://github.com/FloRobart/Themes_for_vsCode.git
  ```

- Exécuter le script '`installateur.bat`' en double cliquant dessus
- Relancer Visual Studio Code
- Vous pouvez maintenant choisir le thème nommé `GitHub Dark Perso` dans les paramètres de l'extension GitHub Theme de Visual Studio Code
- Une fois le script exécuté, vous pouvez supprimer le répertoire `Themes_for_vsCode` cloné précédemment

### Manuellement sur Windows

- Assurez-vous d'avoir installé l'extension '`GitHub Theme`' qui a comme ID :

  > GitHub.github-vscode-theme

  ![image extension github theme](./Images_readme/extention_github_theme.png)

- Cloner le répertoire GitHub :

  ```shell
  git clone https://github.com/FloRobart/Themes_for_vsCode.git
  ```

- Copier le thème dans le répertoire des thèmes de vscode :

  ```batch
  xcopy "path\to\Themes_for_vsCode\Themes\dark-perso.json" "C:\Users\%USERNAME%\.vscode\extensions\github.github-vscode-theme-< version >\themes\dark-perso.json"
  ```

- Modifier le fichier `package.json` pour y ajouter le nouveau thème

    Ajouter le texte suivant comme dans l'exemple ci-dessous

  ```json
  ,
  {
      "label": "GitHub Dark Perso",
      "uiTheme": "vs-dark",
      "path": "./themes/dark-perso.json"
  }
  ```

- Exemple

  ```json
  {
      ...
  
      "contributes": {
          "themes": [
  
              ...
  
              {
                  "label": "GitHub Dark",
                  "uiTheme": "vs-dark",
                  "path": "./themes/dark.json"
              },
              {
                  "label": "GitHub Dark Perso",
                  "uiTheme": "vs-dark",
                  "path": "./themes/dark-perso.json"
              }
          ]
      },
  
      ...
  }
  ```

- Relancer Visual Studio Code
- Vous pouvez maintenant choisir le thème nommé `GitHub Dark Perso` dans les paramètres de l'extension GitHub Theme de Visual Studio Code
- Une fois le thème choisi, vous pouvez supprimer le répertoire `Themes_for_vsCode` cloné précédemment

> Avec cette méthode, le thème est effacé à chaque mise à jour de l'extension GitHub Theme : il faut alors refaire l'installation.

## Développement

- Les couleurs du thème sont dans `Themes/dark-perso.json` ; `build.sh` vérifie qu'elles sont toutes valides avant de construire les paquets.
- Pour publier une nouvelle version, changer le numéro de version dans `packaging/vscode-extension/package.json` et ajouter une entrée avec le même numéro en haut de `packaging/debian/changelog`, puis lancer `./build.sh`.

## Report de bug

Si vous découvrez une erreur, quelle qu'elle soit, cela peut être une faute de frappe ou d'orthographe, une erreur de calcul, une erreur de conception, un bug qui empêche le bon fonctionnement de l'application, ou tout autre problème, merci de me le signaler par mail à l'adresse [florobart.github@gmail.com](mailto:florobart.github@gmail.com). Toutes les erreurs, quelle que soit leur nature ou leur importance, seront traitées le plus rapidement possible.

## Licence

Themes for vsCode est un projet open-source sous licence [GNU General Public License v3.0](https://opensource.org/licenses/GPL-3.0).
