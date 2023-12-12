from pygardenia.wrappers._base_wrapper_class import _BaseWrapperClass

class Files(_BaseWrapperClass):
    """
    Files class.

    :param rainfall: Defaults to ''.
    :param pet: Defaults to ''.
    :param temperature: Defaults to ''.
    :param snow: Defaults to ''.
    :param riverobs: Defaults to ''.
    :param riverpumping: Defaults to ''.
    :param groundwaterobs: Defaults to ''.
    :param groundwaterpumping: Defaults to ''.
    :param tree: Defaults to ''.
    """
    def __init__(
        self,
        rainfall: str = '',
        pet: str = '',
        temperature: str = '',
        snow: str = '',
        riverobs: str = '',
        riverpumping: str = '',
        groundwaterobs: str = '',
        groundwaterpumping: str = '',
        tree: str = '',
        states: str = ''
    ) -> None:
        self.rainfall: str
        self.pet: str
        self.snow: str
        self.riverobs: str
        self.riverpumping: str
        self.groundwaterobs: str
        self.groundwaterpumping: str
        self.tree: str
        self.states: str

    