def the_solo_act(codes: list[int]):
    freq = {}

    # count frequency of each element
    for nums in codes:
        freq[nums] = freq.get(nums, 0) + 1

    # pick elements only whose frequency is 1
    result = []

    for k in codes:
        if freq[k] == 1:
            result.append(k)

    return result
