"""Pass Poetry's private repository credentials into every tox environment.

tox only passes the variables in an environment's pass_env to the commands
it runs, so `op run --env-file=~/.config/op/poetry.env -- tox` resolves the
tokens but `poetry install` inside tox never sees them. This adds them to
pass_env of every environment, also those that set their own pass_env.
"""

from tox.plugin import impl

PASS_ENV = ["POETRY_HTTP_BASIC_*"]


@impl
def tox_add_env_config(env_conf, state):
    pass_env = env_conf._defined["pass_env"]
    post_process = pass_env.post_process
    pass_env.post_process = lambda values: post_process([*values, *PASS_ENV])
