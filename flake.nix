
{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    let
                        check =
                            { config , lib , options , pkgs , ... } :
                                {
                                    config.check.output =
                                        config.check.configuration.runNixOSTest
                                            {
                                                name = "check" ;
                                                nodes.local =
                                                    let
                                                        failure = config.internal.execute config.check.configuration ;
                                                        in
                                                            { config , ... } :
                                                                {
                                                                    config.environment.systemPackages = [ failure ] ;
                                                                } ;
                                                testScript =
                                                    ''
                                                        local.wait_for_unit("multi-user.target")
                                                        local.fail("failure")
                                                        local.succeed("test ! -e /build/flag")
                                                    '' ;
                                        } ;
                                    key = "6411564753423742" ;
                                    options.check =
                                        {
                                            configuration =
                                                {
                                                    arguments = lib.mkOption { default = [ ] ; type = lib.types.listOf lib.types.str ; } ;
                                                    flag = lib.mkOption { default = "/build/flag" ; type = lib.types.str ; } ;
                                                    runNixOSTest = lib.mkOption { default = pkgs.testers.runNixOSTest ; type = lib.types.functionTo lib.types.package ; } ;
                                                    packages = builtins.mapAttrs ( name : value : lib.mkOption { default = null ; type = lib.types.nullOr lib.types.package ; } ) options.configuration.packages ;
                                                    standard-error = lib.mkOption { type = lib.types.str ; } ;
                                                    standard-input = lib.mkOption { default = null ; type = lib.types.nullOr lib.types.str ; } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        checks =
                            { config , lib , pkgs , ... } :
                                {
                                    config.checks =
                                        [
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        check.configuration =
                                                                                            {
                                                                                                arguments = [ "7137711633826735" "8857217555231995" ] ;
                                                                                                standard-error = builtins.toJSON ( { arguments = [ "7137711633826735" "8857217555231995" ] ; standard-input = "5226727327238584" ; } ) ;
                                                                                                standard-input = "5226727327238584" ;
                                                                                            } ;
                                                                                        configuration = { exit-code = 132 ; } ;
                                                                                    }
                                                                            )
                                                                            implementation
                                                                            check
                                                                        ] ;
                                                                } ;
                                                        in eval.config.check.output  ;
                                                description = "with standard-input" ;
                                                enable = true ;
                                            }
                                            {
                                                check =
                                                    let
                                                        eval =
                                                            lib.evalModules
                                                                {
                                                                    specialArgs = { inherit pkgs ; } ;
                                                                    modules =
                                                                        [
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        check.configuration =
                                                                                            {
                                                                                                arguments = [ "3296976568822416" "1713359564735146" ] ;
                                                                                                standard-error = builtins.toJSON ( { arguments = [ "3296976568822416" "1713359564735146" ] ; } ) ;
                                                                                                standard-input = null ;
                                                                                            } ;
                                                                                        configuration = { exit-code = 132 ; } ;
                                                                                    }
                                                                            )
                                                                            implementation
                                                                            check
                                                                        ] ;
                                                                } ;
                                                        in eval.config.check.output ;
                                                description = "without standard-input" ;
                                                enable = true ;
                                            }
                                        ] ;
                                    imports = [ implementation check ] ;
                                    key = "3111117138225881" ;
                                    options.checks =
                                        lib.mkOption
                                            {
                                                type =
                                                    let
                                                        type =
                                                            lib.types.submodule
                                                                {
                                                                    options =
                                                                        {
                                                                            check = lib.mkOption { type = lib.types.package ; } ;
                                                                            description = lib.mkOption { type = lib.types.str ; } ;
                                                                            enable = lib.mkOption { type = lib.types.bool ; } ;
                                                                        } ;
                                                                } ;
                                                            in lib.types.listOf type ;
                                            } ;
                                } ;
                        implementation =
                            { config , lib , options , pkgs , ... } :
                                {
                                    config =
                                        {
                                            internal =
                                                {
                                                     execute =
                                                        check-configuration :
                                                            pkgs.writeShellApplication
                                                                {
                                                                    name = "failure" ;
                                                                    runtimeEnv =
                                                                        {
                                                                            ARGUMENTS_FILE = if check-configuration == null then "" else builtins.toFile "arguments" ( builtins.toJSON check-configuration.arguments ) ;
                                                                            EXIT_CODE = builtins.toString config.configuration.exit-code ;
                                                                            IS_CHECK = if check-configuration == null then "false" else "true" ;
                                                                            IS_PRESENT = if check-configuration == null then "" else if check-configuration.standard-input == null then "false" else "true" ;
                                                                            STANDARD_ERROR_FILE = if check-configuration == null then "" else builtins.toFile "standard-error" check-configuration.standard-error ;
                                                                            STANDARD_INPUT_FILE = if check-configuration == null then "" else if check-configuration.standard-input == null then "" else builtins.toFile "standard-input" check-configuration.standard-input ;
                                                                        } ;
                                                                    runtimeInputs =
                                                                        [
                                                                            ( if check-configuration == null || check-configuration.packages.coreutils == null then config.configuration.packages.coreutils else check-configuration.packages.coreutils )
                                                                            ( if check-configuration == null || check-configuration.packages.jq == null then config.configuration.packages.jq else check-configuration.packages.jq )
                                                                            (
                                                                                pkgs.writeShellApplication
                                                                                    {
                                                                                        name = "check" ;
                                                                                        runtimeEnv =
                                                                                            {
                                                                                                FLAG = if check-configuration == null then "" else check-configuration.flag ;
                                                                                                IS_CHECK = if check-configuration == null then "false" else "true" ;
                                                                                            } ;
                                                                                        runtimeInputs =
                                                                                            [
                                                                                                ( if check-configuration == null || check-configuration.packages.coreutils == null then config.configuration.packages.coreutils else check-configuration.packages.coreutils )
                                                                                                ( if check-configuration == null || check-configuration.packages.jq == null then config.configuration.packages.jq else check-configuration.packages.jq )
                                                                                            ] ;
                                                                                        text =
                                                                                            ''
                                                                                                readonly FLAG IS_CHECK
                                                                                                CODE="$1"
                                                                                                MONIKER="$2"
                                                                                                EXPECTED_FILE="$3"
                                                                                                OBSERVED="$4"
                                                                                                IS_PRESENT="$5"
                                                                                                readonly CODE EXPECTED_FILE MONIKER OBSERVED IS_PRESENT
                                                                                                trip ( ) {
                                                                                                    TRIP="$1"
                                                                                                    printf '%s : %s %s %s %s %s' "$CODE" "$TRIP" "$MONIKER" "$EXPECTED_FILE" "$OBSERVED" "$IS_PRESENT" > "$FLAG"
                                                                                                    exit 0
                                                                                                }
                                                                                                if [[ "$IS_CHECK" == true ]]
                                                                                                then
                                                                                                    if [[ "$IS_PRESENT" == true ]]
                                                                                                    then
                                                                                                        if [[ -n "$EXPECTED_FILE" ]]
                                                                                                        then
                                                                                                            EXPECTED="$( jq --sort-keys '.' "$EXPECTED_FILE" )" || trip 7811551691868251
                                                                                                            readonly EXPECTED
                                                                                                            if [[ "$EXPECTED" != "$OBSERVED" ]]
                                                                                                            then
                                                                                                                printf '%s: %s:  expected %s but observed %s\n' "$CODE" "$MONIKER" "$EXPECTED" "$OBSERVED" > "$FLAG"
                                                                                                            fi
                                                                                                        else
                                                                                                            printf '%s: %s: inconsistent check configuration: output is marked present, but no expected value was configured.\n' "$CODE" "$MONIKER"  > "$FLAG"
                                                                                                        fi
                                                                                                    else
                                                                                                        if [[ -n "$EXPECTED_FILE" ]]
                                                                                                        then
                                                                                                            printf '%s: %s: not expected but observed %s\n' "$CODE" "$MONIKER" "$OBSERVED" > "$FLAG"
                                                                                                        elif [[ -n "$OBSERVED" ]]
                                                                                                        then
                                                                                                            printf '%s: %s: not expected and not expected file provided but observed %s\n' "$CODE" "$MONIKER" "$OBSERVED" > "$FLAG"
                                                                                                        fi
                                                                                                    fi
                                                                                                fi
                                                                                            '' ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                    text =
                                                                        ''
                                                                            readonly ARGUMENTS_FILE EXIT_CODE IS_CHECK IS_PRESENT STANDARD_ERROR_FILE STANDARD_INPUT_FILE
                                                                            OBSERVED_ARGUMENTS="$( jq --null-input --args --sort-keys '$ARGS.positional' "$0" )" || exit 119
                                                                            readonly OBSERVED_ARGUMENTS
                                                                            check 5627494193748831 ARGUMENTS "$ARGUMENTS_FILE" "$OBSERVED_ARGUMENTS" true
                                                                            if [[ -e /dev/fd/0 ]]
                                                                            then
                                                                                OBSERVED_STANDARD_INPUT="$( cat )" || exit 155
                                                                                readonly OBSERVED_STANDARD_INPUT
                                                                                check 3748387583555873 STANDARD_INPUT "$STANDARD_INPUT_FILE" "$OBSERVED_STANDARD_INPUT" "$IS_PRESENT"
                                                                                OBSERVED_STANDARD_ERROR="$( jq --args --raw-input --slurp --sort-keys '{ "arguments" : $ARGS.positional , "standard-input" : . }' "$@" <<< "$OBSERVED_STANDARD_INPUT" )" || exit 115
                                                                                readonly OBSERVED_STANDARD_ERROR
                                                                                check 9775498835466365 STANDARD_ERROR "$STANDARD_ERROR_FILE" "$OBSERVED_STANDARD_ERROR" true
                                                                            else
                                                                                OBSERVED_STANDARD_ERROR="$( jq --null-input --args --sort-keys '{ "arguments" : $ARGS.positional }' "$@" )" || exit 118
                                                                                readonly OBSERVED_STANDARD_ERROR
                                                                                check 4526736673177669 STANDARD_INPUT "$STANDARD_INPUT_FILE" "" "$IS_PRESENT"
                                                                                check 4577419199174818 STANDARD_ERROR "$STANDARD_ERROR_FILE" "$OBSERVED_STANDARD_ERROR" true
                                                                            fi
                                                                            printf '%s\n' "$OBSERVED_STANDARD_ERROR" >&2
                                                                            exit "$EXIT_CODE"
                                                                        '' ;
                                                                } ;
                                                } ;
                                            outputs = builtins.mapAttrs ( name : value : value null ) config.internal ;
                                        } ;
                                    key = "3978893115954812" ;
                                    options =
                                        {
                                            configuration =
                                                {
                                                    exit-code = lib.mkOption { default = 187 ; type = lib.types.ints.between 1 255 ; } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            internal = builtins.mapAttrs ( name : value : ( builtins.removeAttrs value [ "default" ] ) // { readOnly = true ; type = lib.types.functionTo value.type ; } ) options.outputs ;
                                            outputs =
                                                {
                                                    execute = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                                } ;
                                        } ;
                                } ;
                        in
                            {
                                check = check ;
                                checks = checks ;
                                implementation = implementation ;
                            } ;
            } ;
}
