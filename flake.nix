
{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    let
                        check =
                            { config , lib , pkgs , ... } :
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
                                                                    config.inputs.check =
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
                                    in
                                        {
                                            config.output =
                                                pkgs.testers.runNixOSTest
                                                    {
                                                        name = "check" ;
                                                        nodes.local =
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
                                                                                                eval.config.output
                                                                                            ] ;
                                                                                        text =
                                                                                            ''
                                                                                                readonly DIRECTORY FAILURE
                                                                                                if failure
                                                                                                then
                                                                                                    exit "$FAILURE"
                                                                                                elif [[ -f "$DIRECTORY/flag.json" ]]
                                                                                                then
                                                                                                    jq '.' "$DIRECTORY/flag.json"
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
                                                            failure = lib.mkOption { default = 246 ; type = lib.types.ints.between 233 255 ; } ;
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
                            { lib , pkgs , ... } :
                                {
                                    config.output =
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
                                                                            check
                                                                            (
                                                                                { ... } :
                                                                                    {
                                                                                        config.inputs =
                                                                                            {
                                                                                                arguments = [ "2414547739794287" "1471268797685419" ] ;
                                                                                                standard-error = builtins.toJSON { arguments = [ "2414547739794287" "1471268797685419" ] ; standard-input = "1944477394464994" ; } ;
                                                                                                standard-input = "1944477394464994" ;
                                                                                            } ;
                                                                                    }
                                                                            )
                                                                        ] ;
                                                                } ;
                                                        in eval.config.output ;
                                                description =
                                                    ''
                                                        with standard input
                                                    '' ;
                                                enable = true ;
                                            }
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
                                                                                    check = config.inputs.check ;
                                                                                    errors = config.inputs.errors ;
                                                                                    packages = config.inputs.packages ;
                                                                                } ;
                                                                        }
                                                                )
                                                            ] ;
                                                    } ;
                                            in eval.config.output ;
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
                                                                                    directory = lib.mkOption { default = "/build/checker/failure" ; type = lib.types.str ; } ;
                                                                                    errors =
                                                                                        {
                                                                                            arguments = lib.mkOption { default = 224 ; type = lib.types.ints.between 210 232 ; } ;
                                                                                            standard-error = lib.mkOption { default = 203 ; type = lib.types.ints.between 187 209 ; } ;
                                                                                        } ;
                                                                                    invocations =
                                                                                        lib.mkOption
                                                                                            {
                                                                                                type =
                                                                                                    let
                                                                                                        type =
                                                                                                            lib.types.submodule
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
                                                                                            } ;
                                                                                    packages =
                                                                                        {
                                                                                            coreutils = lib.mkOption { default = pkgs.coreutils ; type = lib.types.package ; } ;
                                                                                            jq = lib.mkOption { default = pkgs.jq ; type = lib.types.package ; } ;
                                                                                        } ;
                                                                                } ;
                                                                        } ;
                                                            } ;
                                                    errors =
                                                        {
                                                            planned = lib.mkOption { default = 149 ; type = lib.types.ints.between 141 163 ; } ;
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
                                    config.output =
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
                                                                        '{
                                                                            "exit-code" : $EXIT_CODE ,
                                                                        }' > "$DIRECTORY/flag.json"
                                                                    fi
                                                                    exit "$EXIT_CODE"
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
                                                                STANDARD_ERROR="$( jq '.' "$DIRECTORY/standard-error" )" || exit "$STANDARD_ERROR_EXIT_CODE"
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
                                                                            "standard-output" : $STANDARD_OUTPUT ,
                                                                            "status" : $STATUS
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
                                                        runtimeEnv = { PLANNED_EXIT_CODE = builtins.toString config.inputs.errors.planned ; } ;
                                                        runtimeInputs = [ config.inputs.packages.coreutils config.inputs.packages.jq ] ;
                                                        text =
                                                            ''
                                                                readonly PLANNED_EXIT_CODE
                                                                if [[ -t 0 ]]
                                                                then
                                                                    jq --null-input --args --sort-keys '{ "arguments" : $ARGS.positional }' "$@" >&2
                                                                else
                                                                    STANDARD_INPUT="$( cat )" || exit 155
                                                                    readonly STANDARD_INPUT
                                                                    jq --args --raw-input --slurp --sort-keys '{ "arguments" : $ARGS.positional , "standard-input" : . }' "$@" <<< "$STANDARD_INPUT" >&2
                                                                fi
                                                                exit "$PLANNED"
                                                            '' ;
                                                    } ;
                                            in if config.inputs.check == null then implementation else check ;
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
                                                                                                {
                                                                                                    arguments = lib.mkOption { type = lib.types.ints.between 210 232 ; } ;
                                                                                                    standard-error = lib.mkOption { type = lib.types.ints.between 187 209 ; } ;
                                                                                                } ;
                                                                                            invocations =
                                                                                                lib.mkOption
                                                                                                    {
                                                                                                        type =
                                                                                                            let
                                                                                                                type =
                                                                                                                    lib.types.submodule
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
                                                                                                    } ;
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
                                                        {
                                                            planned = lib.mkOption { type = lib.types.ints.between 141 163 ; } ;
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
                                                                    {
                                                                        planned = lib.mkOption { default = 158 ; type = lib.types.ints.between 141 163 ; } ;
                                                                    } ;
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
