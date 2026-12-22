
package com.fien.backend.like;

import com.fien.backend.post.Post;
import com.fien.backend.post.PostRepository;
import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import java.util.Locale;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class LikeService {

    private final LikeRepository likeRepository;
    private final PostRepository postRepository;
    private final UserRepository userRepository;

    public LikeService(
            LikeRepository likeRepository,
            PostRepository postRepository,
            UserRepository userRepository) {

        this.likeRepository = likeRepository;
        this.postRepository = postRepository;
        this.userRepository = userRepository;
    }

    // Add a like to a post
    @Transactional
    public void addLike(Long postId, String userEmail) {

        NormalUser user = userRepository
                .findByEmail(userEmail.trim().toLowerCase(Locale.ROOT))
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found"));

        Post post = postRepository.findByIdForUpdate(postId)
                .orElseThrow(() ->
                        new ResponseStatusException(
                                HttpStatus.NOT_FOUND,
                                "Post not found"
                        ));

        boolean alreadyLiked =
                likeRepository.existsByUser_UserIdAndPost_PostId(
                        user.getUserId(),
                        postId
                );

        if (alreadyLiked) {
            throw new ResponseStatusException(
                    HttpStatus.CONFLICT,
                    "You have already liked this post"
            );
        }

        Like like = new Like();
        like.setUser(user);
        like.setPost(post);

        likeRepository.save(like);
    }

    // Remove the user's like from a post
    @Transactional
    public void removeLike(Long postId, String userEmail) {

        NormalUser user = userRepository
                .findByEmail(userEmail.trim().toLowerCase(Locale.ROOT))
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found"));

        if (!postRepository.existsById(postId)) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Post not found"
            );
        }

        Like like = likeRepository
                .findByUser_UserIdAndPost_PostId(
                        user.getUserId(),
                        postId
                )
                .orElseThrow(() ->
                        new ResponseStatusException(
                                HttpStatus.NOT_FOUND,
                                "You have not liked this post"
                        ));

        likeRepository.delete(like);
    }

    // Get total likes for a post
    @Transactional(readOnly = true)
    public long getLikesCount(Long postId) {

        if (!postRepository.existsById(postId)) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Post not found"
            );
        }

        return likeRepository.countByPost_PostId(postId);
    }

    // Check if the authenticated user liked a post
    @Transactional(readOnly = true)
    public boolean hasUserLikedPost(Long postId, String userEmail) {

        NormalUser user = userRepository
                .findByEmail(userEmail.trim().toLowerCase(Locale.ROOT))
                .orElseThrow(() ->
                        new IllegalArgumentException("User not found"));

        if (!postRepository.existsById(postId)) {
            throw new ResponseStatusException(
                    HttpStatus.NOT_FOUND,
                    "Post not found"
            );
        }

        return likeRepository.existsByUser_UserIdAndPost_PostId(
                user.getUserId(),
                postId
        );
    }
}
