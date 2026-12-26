
{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    let
                        check =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        pkgs.testers.runNixOSTest
                                            {
                                                name = "check" ;
                                                nodes.client =
                                                    { ... } :
                                                        {
                                                            config.environment.systemPackages =
                                                                [
                                                                    (
                                                                        pkgs.writeShellApplication
                                                                            {
                                                                                name = "execute" ;
                                                                                runtimeEnv =
                                                                                    {
                                                                                        DIRECTORY = config.inputs.directory ;
                                                                                        FAILURE = builtins.toString config.inputs.failure ;
                                                                                    } ;
                                                                                runtimeInputs =
                                                                                    [
                                                                                        config.inputs.packages.coreutils
                                                                                        config.inputs.packages.jq
                                                                                        (
                                                                                            let
                                                                                                eval =
                                                                                                    lib.evalModules
                                                                                                        {
                                                                                                            specialArgs = { inherit pkgs ; } ;
                                                                                                            modules =
                                                                                                                [
                                                                                                                    checker
                                                                                                                    (
                                                                                                                        { ... } :
                                                                                                                            {
                                                                                                                                config.inputs =
                                                                                                                                    {
                                                                                                                                        directory = config.inputs.directory ;
                                                                                                                                        invocations =
                                                                                                                                            [
                                                                                                                                                {
                                                                                                                                                    arguments = config.inputs.arguments ;
                                                                                                                                                    standard-error = config.inputs.standard-error ;
                                                                                                                                                    standard-input = config.inputs.standard-input ;
                                                                                                                                                }
                                                                                                                                            ] ;
                                                                                                                                        packages = config.inputs.packages ;
                                                                                                                                    } ;
                                                                                                                            }
                                                                                                                    )
                                                                                                                ] ;
                                                                                                        } ;
                                                                                                in eval.config.output
                                                                                        )
                                                                                    ] ;
                                                                                text =
                                                                                    ''
                                                                                        readonly DIRECTORY FAILURE
                                                                                        ! failure
                                                                                        if [[ -f "$DIRECTORY/flag.json" ]]
                                                                                        then
                                                                                            jq '.' "$DIRECTORY/flag.json" ]]
                                                                                            exit "$FAILURE"
                                                                                        fi
                                                                                    '' ;
                                                                            }
                                                                    )
                                                                ] ;
                                                        } ;
                                                testScript =
                                                    ''
                                                        local.wait_for_unit("multi-user.target")
                                                        local.succeed("execute")
                                                    '' ;
                                            } ;
                                    key = "5274872736828332" ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                    directory = lib.mkOption { default = "/build/checker/failure" ; type = lib.types.str ; } ;
                                                    failure = lib.mkOption { default = 191 ; type = lib.types.ints.between 1 255 ; } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                    standard-error = lib.mkOption { type = lib.types.str ; } ;
                                                    standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        checks =
                            { lib , ... } :
                                {
                                    config.output =
                                        [
                                        ] ;
                                    key = "7832842669782735" ;
                                    options =
                                        {
                                            output =
                                                lib.mkOption
                                                    {
                                                        readOnly = true ;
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
                                } ;
                        checker =
                            { config , lib , pkgs , ... } :
                                {
                                    config =
                                        {
                                            assertions =
                                                [
                                                    {
                                                        assertion =
                                                            let
                                                                errors = [ config.inputs.check.errors.planned config.inputs.check.errors.standard-error config.inputs.errors.arguments config.inputs.errors.planned ] ;
                                                                in builtins.length errors == builtins.length ( lib.unique errors ) ;
                                                        message = "error codes must be unique" ;
                                                    }
                                                ] ;
                                            output =
                                                let
                                                    eval =
                                                        lib.evalModules
                                                            {
                                                                specialArgs = { inherit pkgs ; } ;
                                                                modules =
                                                                    [
                                                                        implementation
                                                                        (
                                                                            { ... } :
                                                                                {
                                                                                    config.inputs =
                                                                                        {
                                                                                            check = config.inputs.check ;
                                                                                            errors = config.inputs.errors ;
                                                                                            packages = config.inputs.packages ;
                                                                                        } ;
                                                                                }
                                                                        )
                                                                    ] ;
                                                            } ;
                                                    in eval.config.output ;
                                        } ;
                                    key = "5132354416698669" ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    check =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.submodule
                                                                        {
                                                                            options =
                                                                                {
                                                                                    directory = lib.mkOption { default = "/build/check/failure" ; type = lib.types.str ; } ;
                                                                                    errors =
                                                                                        lib.types.addCheck
                                                                                            (
                                                                                                lib.types.submodule
                                                                                                    {
                                                                                                        options =
                                                                                                            {
                                                                                                                arguments = lib.mkOption { default = 114 ; type = lib.types.ints.between 1 255 ; } ;
                                                                                                                standard-error = lib.mkOption { default = 171 ; type = lib.types.ints.between 1 255 ; } ;
                                                                                                            } ;
                                                                                                    }
                                                                                            )
                                                                                            ( value : value.arguments != value.standard-error ) ;
                                                                                    invocations =
                                                                                        let
                                                                                            type =
                                                                                                lib.type.submodule
                                                                                                    {
                                                                                                        options =
                                                                                                            {
                                                                                                                arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                                                                                standard-error = lib.mkOption { type = lib.types.str ; } ;
                                                                                                                standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                                                                            } ;
                                                                                                    } ;
                                                                                            in
                                                                                                lib.types.addCheck
                                                                                                    ( lib.types.listOf type )
                                                                                                    (
                                                                                                        invocations :
                                                                                                            builtins.length invocations ==
                                                                                                                builtins.length
                                                                                                                    (
                                                                                                                        lib.unique
                                                                                                                            (
                                                                                                                                builtins.map
                                                                                                                                    (
                                                                                                                                        invocation :
                                                                                                                                            {
                                                                                                                                                inherit ( invocation ) arguments standard-input ;
                                                                                                                                            }
                                                                                                                                    )
                                                                                                                                    invocations
                                                                                                                            )
                                                                                                                    )
                                                                                                    ) ;
                                                                                    packages =
                                                                                        {
                                                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.jq ; } ;
                                                                                        } ;
                                                                                } ;
                                                                        } ;
                                                            } ;
                                                    errors =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.addCheck
                                                                        (
                                                                            lib.types.submodule
                                                                                {
                                                                                    options =
                                                                                        {
                                                                                            arguments = lib.mkOption { default = 144 ; type = lib.types.ints.between 1 255 ; } ;
                                                                                            planned = lib.mkOption { default = 156 ; type = lib.types.ints.between 1 255 ; } ;
                                                                                        } ;
                                                                                }
                                                                        )
                                                                        ( value : value.arguments != value.planned ) ;
                                                            } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        implementation =
                            { config , lib , pkgs , ... } :
                                {
                                    config =
                                        {
                                            assertions =
                                                [
                                                    {
                                                        assertion =
                                                            if config.inputs.check == null then true
                                                            else
                                                                let
                                                                    errors = [ config.inputs.check.errors.planned config.inputs.check.errors.standard-error config.inputs.errors.arguments config.inputs.errors.planned ] ;
                                                                    in builtins.length errors == builtins.length ( lib.unique errors ) ;
                                                        message = "error codes must be unique" ;
                                                    }
                                                ] ;
                                            output =
                                                let
                                                    check =
                                                        pkgs.writeShellApplication
                                                            {
                                                                name = "failure" ;
                                                                runtimeEnv =
                                                                    {
                                                                        ARGUMENTS_EXIT_CODE = builtins.toString config.inputs.check.errors.arguments ;
                                                                        DIRECTORY = config.inputs.check.directory ;
                                                                        INVOCATIONS = builtins.toFile "invocations.json" ( builtins.toJSON ( builtins.map ( invocation :  invocation // { standard-output = "" ; status = config.inputs.errors.planned ; } ) config.inputs.check.invocations ) ) ;
                                                                        STANDARD_ERROR_EXIT_CODE = builtins.toString config.inputs.check.errors.standard-error ;
                                                                    } ;
                                                                runtimeInputs = [ implementation config.inputs.check.packages.coreutils config.inputs.check.packages.jq ] ;
                                                                text =
                                                                    ''
                                                                        readonly ARGUMENTS_EXIT_CODE DIRECTORY INVOCATIONS STANDARD_ERROR_EXIT_CODE
                                                                        mkdir --parents "$DIRECTORY"
                                                                        cleanup ( ) {
                                                                            EXIT_CODE="$?"
                                                                            readonly EXIT_CODE
                                                                            rm --recursive --force "$DIRECTORY"
                                                                            if [[ "$EXIT_CODE" != 0 ]]
                                                                            then
                                                                                jq \
                                                                                --null-input \
                                                                                --sort-keys \
                                                                                --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                                --argjson EXIT_CODE "$EXIT_CODE" \
                                                                                --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                                --rawfile STANDARD_INPUT "$DIRECTORY/standard-input" \
                                                                                --argjson STANDARD_ERROR "$STANDARD_ERROR" \
                                                                                --rawfile STANDARD_OUTPUT "$DIRECTORY/standard-output" \
                                                                                --argjson STATUS "$STATUS" \
                                                                                '{
                                                                                    "arguments" : $ARGUMENTS ,
                                                                                    "exit-code" : $EXIT_CODE ,
                                                                                    "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                                    "standard-error" : $STANDARD_ERROR ,
                                                                                    "standard-output" $STANDARD_OUTPUT ,
                                                                                    "status" : $STATUS"
                                                                                }' > "$DIRECTORY/flag.json"                                                                      fi
                                                                            exit "$STATUS"
                                                                        }
                                                                        trap cleanup EXIT
                                                                        ARGUMENTS_JSON="$( jq --null-input --args --sort-keys '$ARGS.positional' "$0" )" || exit "$ARGUMENTS_EXIT_CODE"
                                                                        readonly ARGUMENTS_JSON
                                                                        if [[ -t 0 ]]
                                                                        then
                                                                            HAS_STANDARD_INPUT=false
                                                                            readonly HAS_STANDARD_INPUT
                                                                            if failure "$@" > "$DIRECTORY/standard-output" 2> "$DIRECTORY/standard-error"
                                                                            then
                                                                                STATUS="$?"
                                                                                readonly STATUS
                                                                            else
                                                                                STATUS="$?"
                                                                                readonly STATUS
                                                                            fi
                                                                        else
                                                                            HAS_STANDARD_INPUT=true
                                                                            readonly HAS_STANDARD_INPUT
                                                                            cat > "$DIRECTORY/standard-input"
                                                                            if failure "$@" < "$DIRECTORY/standard-input" > "$DIRECTORY/standard-output" 2> "$DIRECTORY/standard-error"
                                                                            then
                                                                                STATUS="$?"
                                                                                readonly STATUS
                                                                            else
                                                                                STATUS="$?"
                                                                                readonly STATUS
                                                                            fi
                                                                        fi
                                                                        STANDARD_ERROR="$( jq '.' "$DIRECTORY/standard-error )" || exit "$STANDARD_ERROR_EXIT_CODE"
                                                                        if ! jq \
                                                                            --exit-status \
                                                                            --sort-keys \
                                                                            --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                            --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                            --rawfile STANDARD_INPUT "$DIRECTORY/standard-input" \
                                                                            --argjson STANDARD_ERROR "$STANDARD_ERROR" \
                                                                            --rawfile STANDARD_OUTPUT "$DIRECTORY/standard-output" \
                                                                            --argjson STATUS "$STATUS" \
                                                                            '
                                                                                {
                                                                                    "arguments" : $ARGUMENTS ,
                                                                                    "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                                    "standard-error" : $STANDARD_ERROR ,
                                                                                    "standard-output" $STANDARD_OUTPUT ,
                                                                                    "status" : $STATUS"
                                                                                } as $observed |
                                                                                any(.[]; . == $observed)
                                                                            ' "$INVOCATIONS" > /dev/null 2>&1
                                                                        then
                                                                            jq \
                                                                            --null-input \
                                                                            --sort-keys \
                                                                            --argjson ARGUMENTS "$ARGUMENTS_JSON" \
                                                                            --argjson HAS_STANDARD_INPUT "$HAS_STANDARD_INPUT" \
                                                                            --rawfile STANDARD_INPUT "$DIRECTORY/standard-input" \
                                                                            --argjson STANDARD_ERROR "$STANDARD_ERROR" \
                                                                            --rawfile STANDARD_OUTPUT "$DIRECTORY/standard-output" \
                                                                            --argjson STATUS "$STATUS" \
                                                                            '{
                                                                                "arguments" : $ARGUMENTS ,
                                                                                "standard-input" : ( if $HAS_STANDARD_INPUT then $STANDARD_INPUT else null end ) ,
                                                                                "standard-error" : $STANDARD_ERROR ,
                                                                                "standard-output" $STANDARD_OUTPUT ,
                                                                                "status" : $STATUS"
                                                                            }' > "$DIRECTORY/flag.json"
                                                                        fi
                                                                    '' ;
                                                            } ;
                                                    implementation =
                                                        pkgs.writeShellApplication
                                                            {
                                                                name = "failure" ;
                                                                runtimeEnv = { ARGUMENTS_EXIT_CODE = builtins.toString config.inputs.errors.arguments ; PLANNED_EXIT_CODE = builtins.toString config.inputs.errors.planned ; } ;
                                                                runtimeInputs = [ config.inputs.packages.coreutils config.inputs.packages.jq ] ;
                                                                text =
                                                                    ''
                                                                        readonly ARGUMENTS_EXIT_CODE PLANNED_EXIT_CODE
                                                                        ARGUMENTS_JSON="$( jq --null-input --args --sort-keys '$ARGS.positional' "$0" )" || exit "$ARGUMENTS_EXIT_CODE"
                                                                        readonly ARGUMENTS_JSON
                                                                        if [[ -t 0 ]]
                                                                        then
                                                                            jq --null-input --args --sort-keys '{ "arguments" : $ARGS.positional }' "$@" )" >&2
                                                                        else
                                                                            STANDARD_INPUT="$( cat )" || exit 155
                                                                            readonly STANDARD_INPUT
                                                                            jq --args --raw-input --slurp --sort-keys '{ "arguments" : $ARGS.positional , "standard-input" : . }' "$@" <<< "$STANDARD_INPUT" )" >&2
                                                                        fi
                                                                        exit "$PLANNED"
                                                                    '' ;
                                                            } ;
                                                    in if config.inputs.check == null then implementation else check ;
                                        } ;
                                    key = "2528657388471788" ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    check =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    let
                                                                        type =
                                                                            lib.types.submodule
                                                                                {
                                                                                    options =
                                                                                        {
                                                                                            directory = lib.mkOption { type = lib.types.str ; } ;
                                                                                            errors =
                                                                                                lib.types.addCheck
                                                                                                    (
                                                                                                        lib.types.submodule
                                                                                                            {
                                                                                                                options =
                                                                                                                    {
                                                                                                                        arguments = lib.mkOption { type = lib.types.ints.between 1 255 ; } ;
                                                                                                                        standard-error = lib.mkOption { type = lib.types.ints.between 1 255 ; } ;
                                                                                                                    } ;
                                                                                                            }
                                                                                                    )
                                                                                                    ( value : value.arguments != value.standard-error ) ;
                                                                                            invocations =
                                                                                                let
                                                                                                    type =
                                                                                                        lib.type.submodule
                                                                                                            {
                                                                                                                options =
                                                                                                                    {
                                                                                                                        arguments = lib.mkOption { type = lib.types.listOf lib.types.str ; } ;
                                                                                                                        standard-error = lib.mkOption { type = lib.types.str ; } ;
                                                                                                                        standard-input = lib.mkOption { type = lib.types.nullOr lib.types.str ; } ;
                                                                                                                    } ;
                                                                                                            } ;
                                                                                                    in
                                                                                                        lib.types.addCheck
                                                                                                            ( lib.types.listOf type )
                                                                                                            (
                                                                                                                invocations :
                                                                                                                    builtins.length invocations ==
                                                                                                                        builtins.length
                                                                                                                            (
                                                                                                                                lib.unique
                                                                                                                                    (
                                                                                                                                        builtins.map
                                                                                                                                            (
                                                                                                                                                invocation :
                                                                                                                                                    {
                                                                                                                                                        inherit ( invocation ) arguments standard-input ;
                                                                                                                                                    }
                                                                                                                                            )
                                                                                                                                            invocations
                                                                                                                                    )
                                                                                                                            )
                                                                                                            ) ;
                                                                                            packages =
                                                                                                {
                                                                                                    coreutils = lib.mkOption { type = lib.types.package ; } ;
                                                                                                    jq = lib.mkOption { type = lib.types.package ; } ;
                                                                                                } ;
                                                                                        } ;
                                                                                } ;
                                                                        in lib.types.nullOr type ;
                                                            } ;
                                                    errors =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.addCheck
                                                                        (
                                                                            lib.types.submodule
                                                                                {
                                                                                    options =
                                                                                        {
                                                                                            arguments = lib.mkOption { type = lib.types.ints.between 1 255 ; } ;
                                                                                            planned = lib.mkOption { type = lib.types.ints.between 1 255 ; } ;
                                                                                        } ;
                                                                                }
                                                                        )
                                                                        ( value : value.arguments != value.planned ) ;
                                                            } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { type = lib.types.package ; } ;
                                                            jq = lib.mkOption { type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        user =
                            { config , lib , pkgs , ... } :
                                {
                                    config.output =
                                        let
                                            eval =
                                                lib.evalModules
                                                    {
                                                        specialArgs = { inherit pkgs ; } ;
                                                        modules =
                                                            [
                                                                implementation
                                                                (
                                                                    { ... } :
                                                                        {
                                                                            config.inputs =
                                                                                {
                                                                                    check = null ;
                                                                                    errors = config.inputs.errors ;
                                                                                    packages = config.inputs.packages ;
                                                                                } ;
                                                                        }
                                                                )
                                                            ] ;
                                                    } ;
                                            in eval.config.output ;
                                    key = "8517431413735439" ;
                                    options =
                                        {
                                            inputs =
                                                {
                                                    errors =
                                                        lib.mkOption
                                                            {
                                                                type =
                                                                    lib.types.addCheck
                                                                        (
                                                                            lib.types.submodule
                                                                                {
                                                                                    options =
                                                                                        {
                                                                                            arguments = lib.mkOption { default = 180 ; type = lib.types.ints.between 1 255 ; } ;
                                                                                            planned = lib.mkOption { default = 128 ; type = lib.types.ints.between 1 255 ; } ;
                                                                                        } ;
                                                                                }
                                                                        )
                                                                        ( value : value.arguments != value.planned ) ;
                                                            } ;
                                                    packages =
                                                        {
                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                        } ;
                                                } ;
                                            output = lib.mkOption { readOnly = true ; type = lib.types.package ; } ;
                                        } ;
                                } ;
                        in
                            {
                                check = check ;
                                checks = checks ;
                                implementation = implementation ;
                                user = user ;
                            } ;
            } ;
}
